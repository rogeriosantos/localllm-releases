#!/bin/sh
# Public installer: curl -fsSL https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.sh | sh
set -eu

fail() { printf 'localllm: %s\n' "$*" >&2; exit 1; }
command -v curl >/dev/null 2>&1 || fail 'curl is required.'
case "$(uname -s)" in
  Linux) platform=linux ;;
  Darwin) platform=mac ;;
  *) fail 'Use install.ps1 on Windows. This installer supports Linux and macOS.' ;;
esac
case "$(uname -m)" in
  x86_64|amd64) arch=x64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) fail "Unsupported architecture: $(uname -m)" ;;
esac
# A Rosetta terminal can run the native Apple Silicon program.
if [ "$platform" = mac ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then arch=arm64; fi
asset="localllm-$platform-$arch"
install_dir=${LOCALLLM_INSTALL_DIR:-"$HOME/.local/bin"}
case "$install_dir" in /*) ;; *) fail 'LOCALLLM_INSTALL_DIR must be an absolute path.' ;; esac
case "$install_dir" in *'
'*) fail 'The install path must not contain a newline.' ;; esac
download_dir=$(mktemp -d)
stage=''
trap 'rm -rf "$download_dir"; if [ -n "$stage" ]; then rm -f "$stage"; fi' 0
trap 'exit 130' INT
trap 'exit 143' TERM
repo=https://github.com/rogeriosantos/localllm-releases
version=${LOCALLLM_VERSION:-}
if [ -z "$version" ]; then
  curl -fsSL --retry 3 https://api.github.com/repos/rogeriosantos/localllm-releases/releases/latest -o "$download_dir/release.json"
  version=$(sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' "$download_dir/release.json")
fi
case "$version" in ''|*[!a-zA-Z0-9._-]*) fail 'Could not resolve a valid release version.' ;; esac
printf 'Installing localllm %s (%s)…\n' "$version" "$asset"
curl -fsSL --retry 3 "$repo/releases/download/$version/$asset" -o "$download_dir/$asset"
curl -fsSL --retry 3 "$repo/releases/download/$version/SHA256SUMS" -o "$download_dir/SHA256SUMS"
expected=$(awk -v file="$asset" '$2 == file { print $1 }' "$download_dir/SHA256SUMS")
[ "${#expected}" -eq 64 ] || fail 'Missing or ambiguous checksum.'
case "$expected" in *[!0-9a-f]*) fail 'Invalid checksum.' ;; esac
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$download_dir/$asset" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
  actual=$(shasum -a 256 "$download_dir/$asset" | awk '{print $1}')
else
  fail 'sha256sum or shasum is required.'
fi
[ "$actual" = "$expected" ] || fail 'Checksum mismatch; installation stopped.'
chmod 755 "$download_dir/$asset"
if [ "$platform" = mac ]; then codesign --verify --strict "$download_dir/$asset"; fi
# Validate before replacing an existing working installation.
"$download_dir/$asset" --version
mkdir -p "$install_dir"
stage=$(mktemp "$install_dir/.localllm.XXXXXX")
cp "$download_dir/$asset" "$stage"
chmod 755 "$stage"
mv -f "$stage" "$install_dir/localllm"
stage=''

if [ "${LOCALLLM_NO_PATH:-0}" != 1 ]; then
  case ":$PATH:" in
    *":$install_dir:"*) ;;
    *)
      escaped_dir=$(printf '%s' "$install_dir" | sed "s/'/'\\\\''/g")
      case "${SHELL:-/bin/sh}" in
        */zsh) profile=${ZDOTDIR:-"$HOME"}/.zshrc ;;
        */bash) if [ "$platform" = mac ]; then profile=$HOME/.bash_profile; else profile=$HOME/.bashrc; fi ;;
        */fish) profile=${XDG_CONFIG_HOME:-"$HOME/.config"}/fish/conf.d/localllm.fish ;;
        *) profile=$HOME/.profile ;;
      esac
      case "${SHELL:-/bin/sh}" in
        */fish) path_line="fish_add_path '$escaped_dir' # localllm" ;;
        *) path_line="export PATH='$escaped_dir':\"\$PATH\" # localllm" ;;
      esac
      mkdir -p "$(dirname "$profile")"
      if ! grep -Fqx "$path_line" "$profile" 2>/dev/null; then
        printf '\n%s\n' "$path_line" >> "$profile"
      fi
      printf 'Added PATH setup to %s\n' "$profile"
      ;;
  esac
fi
printf '\nInstalled: %s/localllm\nOpen a new terminal and run: localllm\n' "$install_dir"
