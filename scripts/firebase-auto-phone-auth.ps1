# Configures Firebase Phone OTP for HISVO (SHA keys + fresh google-services.json).
# Run once: .\scripts\firebase-auto-phone-auth.ps1
Set-Location $PSScriptRoot\..

$projectId = "hisvo-6241d"
$androidAppId = "1:980987536138:android:09c3bf6c70251cab81d0f3"
$gsPath = "android\app\google-services.json"

Write-Host "`n=== HISVO Firebase Phone OTP setup ===" -ForegroundColor Cyan

Write-Host "`n[1/5] Sign in to Firebase (browser opens — use the Google account for project $projectId)..." -ForegroundColor Yellow
firebase login --reauth
firebase use $projectId

$ks = Join-Path $env:USERPROFILE ".android\debug.keystore"
if (-not (Test-Path $ks)) { throw "Debug keystore missing: $ks" }
$out = keytool -list -v -alias androiddebugkey -keystore $ks -storepass android -keypass android 2>&1
$sha1 = (($out | Select-String "SHA1:\s*(\S+)").Matches[0].Groups[1].Value) -replace ':',''
$sha256 = (($out | Select-String "SHA256:\s*(\S+)").Matches[0].Groups[1].Value) -replace ':',''
Write-Host "SHA-1:   $sha1"
Write-Host "SHA-256: $sha256"

Write-Host "`n[2/5] Register SHA on Android app..." -ForegroundColor Yellow
foreach ($args in @(
    @($sha1, "SHA_1"),
    @($sha256, "SHA_256")
)) {
    $h = $args[0]; $t = $args[1]
    firebase apps:android:sha:create $androidAppId $h --type $t --project $projectId 2>&1 | ForEach-Object {
        if ($_ -match "already exists") { Write-Host "  $t already registered" -ForegroundColor DarkYellow }
        else { $_ }
    }
}

Write-Host "`n[3/5] Open Firebase Console — turn ON Phone + Email/Password, allow India SMS..." -ForegroundColor Yellow
Write-Host "      (Browser tabs — enable both providers, then SMS region policy → Allow or India.)"
Start-Process "https://console.firebase.google.com/project/$projectId/authentication/providers"
Start-Sleep -Seconds 2
Start-Process "https://console.firebase.google.com/project/$projectId/authentication/settings"
Read-Host "Press Enter after Phone + Email are Enabled and India SMS is allowed"

Write-Host "`n[4/5] Download google-services.json..." -ForegroundColor Yellow
firebase apps:sdkconfig ANDROID $androidAppId --out $gsPath --project $projectId

$json = Get-Content $gsPath -Raw | ConvertFrom-Json
if (@($json.client[0].oauth_client).Count -eq 0) {
    Write-Host "WARN: oauth_client empty — wait 2 min, press Enter to retry download..." -ForegroundColor Yellow
    Read-Host
    firebase apps:sdkconfig ANDROID $androidAppId --out $gsPath --project $projectId
}

Write-Host "`n[5/5] Build debug APK..." -ForegroundColor Yellow
& "$PSScriptRoot\..\flutter.cmd" build apk --debug
Write-Host "`nDone. Run: flutter install -d <device> --debug`n" -ForegroundColor Green