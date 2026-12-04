# HISVO – run on connected Android phone (USB debugging)
$env:JAVA_HOME = (Get-ChildItem "C:\Program Files\Microsoft\jdk-*" -Directory | Sort-Object Name -Descending | Select-Object -First 1).FullName
$env:ANDROID_HOME = "D:\Hisvo\.sdk\Android\Sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:FLUTTER_ROOT = "D:\Hisvo\.sdk\flutter"
$env:Path = "$env:JAVA_HOME\bin;$env:FLUTTER_ROOT\bin;$env:ANDROID_HOME\platform-tools;$env:ANDROID_HOME\cmdline-tools\latest\bin;" + $env:Path

Set-Location $PSScriptRoot

Write-Host "Checking devices..."
& adb devices
flutter devices
flutter pub get
flutter run