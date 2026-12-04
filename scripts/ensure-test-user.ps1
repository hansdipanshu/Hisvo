# Creates Firebase Auth + RTDB mapping for User ID "test" / password "test".
param(
  [string]$UserId = "test",
  [string]$Password = "test00",
  [string]$DisplayName = "Test User",
  [string]$AuthEmail = "test.account@hisvo-dev.app"
)

Set-Location $PSScriptRoot\..

$gs = Get-Content "android\app\google-services.json" -Raw | ConvertFrom-Json
$apiKey = $gs.client[0].api_key[0].current_key
$dbUrl = $gs.project_info.firebase_url.TrimEnd('/')

$signUpUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey"
$signInUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey"

function Invoke-Auth($url) {
  $body = @{ email = $AuthEmail; password = $Password; returnSecureToken = $true } | ConvertTo-Json
  return Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json; charset=UTF-8" -Body $body
}

$token = $null
$uid = $null
try {
  $res = Invoke-Auth $signUpUrl
  $token = $res.idToken
  $uid = $res.localId
  Write-Host "Created Firebase user $AuthEmail (uid $uid)" -ForegroundColor Green
} catch {
  $raw = $_.ErrorDetails.Message
  Write-Host "Sign-up skipped ($raw)" -ForegroundColor DarkYellow
  $res = Invoke-Auth $signInUrl
  $token = $res.idToken
  $uid = $res.localId
  Write-Host "Signed in as $AuthEmail (uid $uid)" -ForegroundColor Yellow
}

$id = $UserId.ToLower()
$profile = @{
  uid = $uid
  phone = ""
  displayName = $DisplayName
  authEmail = $AuthEmail
  email = $AuthEmail
  countryIso = "IN"
  verifyMethod = "password"
}
$userProfile = @{
  userId = $id
  phone = ""
  displayName = $DisplayName
  authEmail = $AuthEmail
  email = $AuthEmail
  countryIso = "IN"
  verifyMethod = "password"
  emailVerified = $true
}

$patch = @{
  "usernames/$id" = $profile
  "users/$uid/profile" = $userProfile
}
$json = $patch | ConvertTo-Json -Depth 6 -Compress

$rtdbUri = "$dbUrl/.json?auth=$token"
Invoke-RestMethod -Method Patch -Uri $rtdbUri -ContentType "application/json" -Body $json | Out-Null

Write-Host "RTDB usernames/$id ready. Login: User ID '$id', password '$Password'." -ForegroundColor Green