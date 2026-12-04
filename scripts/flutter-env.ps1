# Source once per PowerShell session from repo root:  . .\scripts\flutter-env.ps1
$HisvoRoot = Split-Path $PSScriptRoot -Parent
$FlutterBin = Join-Path $HisvoRoot ".sdk\flutter\bin"
$AndroidSdk = Join-Path $HisvoRoot ".sdk\Android\Sdk"

if (Test-Path $FlutterBin) {
    $env:Path = "$FlutterBin;$env:Path"
}
if (Test-Path $AndroidSdk) {
    $env:ANDROID_HOME = $AndroidSdk
    $env:ANDROID_SDK_ROOT = $AndroidSdk
    $env:Path = "$AndroidSdk\platform-tools;$AndroidSdk\cmdline-tools\latest\bin;$env:Path"
}

Write-Host "Flutter: $(if (Get-Command flutter -ErrorAction SilentlyContinue) { (flutter --version 2>&1 | Select-Object -First 1) } else { 'not found' })"