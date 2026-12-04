# Run once after Flutter SDK is installed and on PATH.
# Creates platform folders (android/ios/web) without overwriting lib/.

Set-Location $PSScriptRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Error "Flutter not found on PATH. Install from https://docs.flutter.dev/get-started/install/windows"
  exit 1
}

flutter create . --project-name hisvo --org com.ourpixel.hisvo
flutter pub get
Write-Host "Done. Run: flutter run -d chrome (or your device)"