# Add HISVO Flutter + Android tools to THIS PowerShell session only.
# Run from repo root:  . .\scripts\use-hisvo-cli.ps1
. "$PSScriptRoot\flutter-env.ps1"
function flutter { & (Join-Path (Split-Path $PSScriptRoot -Parent) ".sdk\flutter\bin\flutter.bat") @args }
function dart { & (Join-Path (Split-Path $PSScriptRoot -Parent) ".sdk\flutter\bin\dart.bat") @args }
Write-Host "Commands available: flutter, dart, build via .\build-apk.ps1" -ForegroundColor Cyan