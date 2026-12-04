# Prints Android SHA fingerprints and checks google-services.json for Phone Auth readiness.
Set-Location $PSScriptRoot\..

Write-Host "`n=== HISVO Firebase Phone Auth check ===" -ForegroundColor Cyan
Write-Host "Project: hisvo-6241d  Package: com.hisvo.hisvo`n"

$ks = Join-Path $env:USERPROFILE ".android\debug.keystore"
if (Test-Path $ks) {
  Write-Host "Debug keystore SHA (add to Firebase Console):" -ForegroundColor Yellow
  keytool -list -v -keystore $ks -alias androiddebugkey -storepass android -keypass android 2>$null |
    Select-String -Pattern "SHA1:|SHA256:"
} else {
  Write-Host "Debug keystore not found at $ks" -ForegroundColor Red
}

$gs = Join-Path (Get-Location) "android\app\google-services.json"
if (Test-Path $gs) {
  $json = Get-Content $gs -Raw | ConvertFrom-Json
  $oauth = $json.client[0].oauth_client
  if ($null -eq $oauth -or $oauth.Count -eq 0) {
    Write-Host "`nWARN: google-services.json has empty oauth_client." -ForegroundColor Red
    Write-Host "  → Add SHA-1/SHA-256 in Firebase, download new google-services.json, rebuild app.`n"
  } else {
    Write-Host "`nOK: google-services.json has oauth_client entries ($($oauth.Count)).`n" -ForegroundColor Green
  }
} else {
  Write-Host "Missing android/app/google-services.json" -ForegroundColor Red
}

Write-Host "Console checklist:"
Write-Host "  1. Authentication → Sign-in method → Phone + Email/Password ON"
Write-Host "  2. Authentication → Settings → SMS region policy → India (IN) allowed"
Write-Host "  3. Project settings → Android app → SHA fingerprints added"
Write-Host "See tool/firebase_phone_auth_setup.md`n"