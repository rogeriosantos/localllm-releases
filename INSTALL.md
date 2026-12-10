# Install localllm

## Linux / macOS

```sh
curl -fsSL https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.sh | sh
```

The installer detects Linux or macOS and x64 or ARM64, verifies the download, installs to `~/.local/bin/localllm`, and adds that directory to your shell startup file when needed. Apple Silicon is detected even from a Rosetta terminal. Requires `curl` and standard system utilities; Linux binaries use glibc.

## Windows

Paste into PowerShell:

```powershell
irm https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.ps1 | iex
```

The installer verifies the Windows x64 executable and runs its user installer. It installs to `%LOCALAPPDATA%\Programs\localllm` and adds that folder to your user PATH. Close running localllm sessions before upgrading on Windows.

## Start

**Open a new terminal**, go to your project folder, and run:

```sh
localllm
```

No GitHub login, Bun or administrator access is required. Downloads are hosted in the [public release repository](https://github.com/rogeriosantos/localllm-releases/releases/latest); the source repository remains private.

Use `/setup` to choose a model connection and model. A model is not bundled. Settings and saved sessions live under `~/.localllm` (your user profile on Windows).

Automatic handovers are enabled by default. In `/setup` → **Memory**, the default context limit is **75%**. An existing explicit token cap can lower that limit. `/context` reports the effective budget.

## Upgrade and options

Run the same one-liner again to install the latest release. Settings and sessions are preserved. Each run resolves a single release version before downloading the executable and checksums, so those files match.

Optional environment variables:

| Variable | Effect |
| --- | --- |
| `LOCALLLM_VERSION` | Pin a release, for example `v0.4.0` |
| `LOCALLLM_INSTALL_DIR` | Override the installation directory with an absolute path |
| `LOCALLLM_NO_PATH=1` | Linux/macOS only: skip shell startup file changes |

For example, to pin a release on Linux/macOS:

```sh
curl -fsSL https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.sh | LOCALLLM_VERSION=v0.4.0 sh
```

Or in PowerShell:

```powershell
$env:LOCALLLM_VERSION = 'v0.4.0'
irm https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.ps1 | iex
```

## Verify

```sh
localllm --version
```

For v0.4.0 this prints `localllm 0.4.0`. If a different version appears, check `command -v localllm` on Linux/macOS or `Get-Command localllm` in PowerShell for an older installation earlier on PATH.

Mac binaries are ad-hoc signed, without Apple Developer ID signing or notarization. Their architectures and signature hashes were checked during cross-compilation; the installer also runs Apple's signature verifier and the executable before installation. Native macOS and Windows runtime testing was not available in the Linux build environment.

## Uninstall

On Linux/macOS:

```sh
rm -f "$HOME/.local/bin/localllm"
```

On Windows:

```powershell
localllm uninstall
```

Both keep your settings and sessions. If you used a custom installation directory on Linux/macOS, remove the executable there instead. Keep `~/.local/bin` on PATH if other programs use it.

## Build Mac binaries from source

For source collaborators with Bun installed:

```sh
bun install --frozen-lockfile
bun run build:mac
```

Outputs are `dist/release/localllm-mac-arm64` and `dist/release/localllm-mac-x64`. The build verifies each architecture and repairs and verifies ad-hoc code signatures before publishing the local output.
