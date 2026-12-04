# Build APK without global Flutter on PATH.
# Usage:
#   .\build-apk.ps1              # release APK (default)
#   .\build-apk.ps1 -Debug       # debug APK
#   .\build-apk.ps1 -Install     # build + install on device b895bd44
param(
    [switch]$Debug,
    [switch]$Install,
    [string]$Device = "b895bd44"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
. "$PSScriptRoot\scripts\flutter-env.ps1"

Remove-Item Env:ALL_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:HTTP_PROXY -ErrorAction SilentlyContinue
Remove-Item Env:HTTPS_PROXY -ErrorAction SilentlyContinue
$env:JAVA_TOOL_OPTIONS = "-Djava.net.useSystemProxies=false"

$flutterBat = Join-Path $PSScriptRoot ".sdk\flutter\bin\flutter.bat"
if (-not (Test-Path $flutterBat)) {
    throw "Flutter SDK not found at $flutterBat"
}

$mode = if ($Debug) { "debug" } else { "release" }
$buildArg = if ($Debug) { @('apk', '--debug') } else { @('apk', '--release') }

Write-Host "Building $mode APK via Flutter..."
$prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& $flutterBat build @buildArg 2>&1 | Tee-Object -Variable flutterLog | Out-Host
$flutterExit = $LASTEXITCODE
$ErrorActionPreference = $prevEap

if ($flutterExit -ne 0) {
    Write-Host "Flutter/Gradle wrapper failed (often proxy/network). Using local Gradle..." -ForegroundColor Yellow
    $localGradle = Get-ChildItem "$env:USERPROFILE\.gradle\wrapper\dists\gradle-9.5.0-all\*\gradle-9.5.0\bin\gradle.bat" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $localGradle) {
        throw "Local Gradle 9.5 not found. Fix network and run once: cd android; .\gradlew.bat --version"
    }
    $assemble = if ($Debug) { "assembleDebug" } else { "assembleRelease" }
    $compile = if ($Debug) { "compileFlutterBuildDebug" } else { "compileFlutterBuildRelease" }
    & $localGradle.FullName -p "$PSScriptRoot\android" ":app:$compile" ":app:$assemble" --no-daemon
    if ($LASTEXITCODE -ne 0) { throw "Gradle build failed." }
}

$apk = if ($Debug) {
    Join-Path $PSScriptRoot "build\app\outputs\flutter-apk\app-debug.apk"
} else {
    Join-Path $PSScriptRoot "build\app\outputs\flutter-apk\app-release.apk"
}

if (-not (Test-Path $apk)) {
  throw "APK not found at $apk"
}

Write-Host ""
Write-Host "APK ready: $apk" -ForegroundColor Green
Write-Host "Size: $([math]::Round((Get-Item $apk).Length / 1MB, 1)) MB"

if ($Install) {
    $adb = Join-Path $PSScriptRoot ".sdk\Android\Sdk\platform-tools\adb.exe"
    if (-not (Test-Path $adb)) { $adb = "adb" }
    & $adb -s $Device install -r $apk
    if ($LASTEXITCODE -ne 0) { throw "adb install failed." }
    Write-Host "Installed on $Device" -ForegroundColor Green
}