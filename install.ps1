# Installs the latest F1 Console release (Windows, 64-bit).
#
# F1 Console is a folder (the program plus the files it loads), installed to %LOCALAPPDATA%\f1console, and that folder
# is added to your user PATH so that typing `f1console` works. `f1console uninstall` removes both.
#
# This file is published from the f1console-releases repo; keep the two copies the same.
$ErrorActionPreference = "Stop"

$repo = "josejmorales/f1console-releases"
$asset = "f1console-windows-x64.zip"
$dir = Join-Path $env:LOCALAPPDATA "f1console"
$base = "https://github.com/$repo/releases/latest/download"
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("f1console-" + [guid]::NewGuid())
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

try {
    Write-Host "Downloading F1 Console..."
    Invoke-WebRequest "$base/$asset" -OutFile (Join-Path $tmp $asset) -UseBasicParsing
    Invoke-WebRequest "$base/SHA256SUMS" -OutFile (Join-Path $tmp "SHA256SUMS") -UseBasicParsing

    $line = Get-Content (Join-Path $tmp "SHA256SUMS") | Where-Object { $_ -match ([regex]::Escape($asset) + "\s*$") } | Select-Object -First 1
    $expected = if ($line) { ($line -split "\s+")[0].ToLower() } else { "" }
    $actual = (Get-FileHash (Join-Path $tmp $asset) -Algorithm SHA256).Hash.ToLower()
    if (-not $expected -or $expected -ne $actual) {
        throw "Checksum mismatch, not installing."
    }

    Expand-Archive -Path (Join-Path $tmp $asset) -DestinationPath (Join-Path $tmp "unpacked")
    $unpacked = Join-Path $tmp "unpacked\f1console"
    if (-not (Test-Path (Join-Path $unpacked "f1console.exe")) -or -not (Test-Path (Join-Path $unpacked "_internal"))) {
        throw "The download didn't contain the program, not installing."
    }

    # Replace any earlier copy (the whole folder, so no stale files are left). If F1 Console is running, close it first.
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
    Move-Item -Force $unpacked $dir
    Write-Host "Installed F1 Console to $dir"

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($userPath -split ";") -notcontains $dir) {
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$dir", "User")
        Write-Host "Added $dir to your PATH. Open a new terminal window to use it."
    }
    Write-Host ""
    Write-Host "Run: f1console"
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
