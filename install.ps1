# Public installer: irm https://github.com/rogeriosantos/localllm-releases/releases/latest/download/install.ps1 | iex
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT') { throw 'Use install.sh on Linux or macOS.' }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $version = $env:LOCALLLM_VERSION
    if (-not $version) {
        $version = (Invoke-RestMethod 'https://api.github.com/repos/rogeriosantos/localllm-releases/releases/latest').tag_name
    }
    if (-not $version -or $version -notmatch '^[a-zA-Z0-9._-]+$') { throw 'Could not resolve a valid release version.' }
    $base = "https://github.com/rogeriosantos/localllm-releases/releases/download/$version"
    $downloadDir = Join-Path ([IO.Path]::GetTempPath()) ('localllm-' + [Guid]::NewGuid())
    New-Item -ItemType Directory -Path $downloadDir | Out-Null
    try {
        Write-Host "Installing localllm $version (Windows x64)..."
        $exe = Join-Path $downloadDir 'localllm.exe'
        $checksums = Join-Path $downloadDir 'SHA256SUMS'
        Invoke-WebRequest "$base/localllm.exe" -OutFile $exe -UseBasicParsing
        Invoke-WebRequest "$base/SHA256SUMS" -OutFile $checksums -UseBasicParsing
        $checksumLines = @(Get-Content $checksums | Where-Object { $_ -cmatch '^[a-f0-9]{64}  localllm\.exe$' })
        if ($checksumLines.Count -ne 1) { throw 'Missing or ambiguous Windows checksum.' }
        $expected = ($checksumLines[0] -split '\s+')[0]
        if ((Get-FileHash $exe -Algorithm SHA256).Hash -ine $expected) { throw 'Checksum mismatch; installation stopped.' }
        & $exe --version
        if ($LASTEXITCODE -ne 0) { throw 'The downloaded executable could not run.' }
        & $exe install --no-setup
        if ($LASTEXITCODE -ne 0) { throw "Installer failed with exit code $LASTEXITCODE" }
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
        Write-Host 'Installed. Open a new terminal and run: localllm'
    } finally {
        Remove-Item -LiteralPath $downloadDir -Recurse -Force
    }
}
