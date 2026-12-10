# localllm releases

Public installers and compiled binaries for localllm, a coding agent with automatic task handovers and smart context management.

## Install a release

**Linux / macOS** — paste into your terminal:

```sh
curl -fsSL https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.sh | sh
```

**Windows** — paste into PowerShell:

```powershell
irm https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.ps1 | iex
```

Open a new terminal and run `localllm` from any project folder. The installers select the binary, verify its SHA-256 checksum and set up PATH. No GitHub login, Bun or administrator access is required.

Supports Linux x64/ARM64, macOS Apple Silicon/Intel and Windows x64. See the [installation guide](INSTALL.md) for options, upgrades and removal, or [public downloads](https://github.com/rogeriosantos/localllm-releases/releases/latest).


Source code is maintained separately. Release assets include SHA-256 checksums.
