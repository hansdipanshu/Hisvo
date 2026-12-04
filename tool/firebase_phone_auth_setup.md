# HISVO Firebase Phone OTP — end-to-end setup

Project: **hisvo-6241d** · Package: **com.hisvo.hisvo**

Errors like *“operation is not allowed”* and *“SMS unable to be sent until this region enabled”* come from **Firebase Console configuration**, not from Flutter bugs.

## 1. Enable sign-in providers

[Firebase Console → Authentication → Sign-in method](https://console.firebase.google.com/project/hisvo-6241d/authentication/providers)

| Provider        | Required for                          |
|-----------------|---------------------------------------|
| **Email/Password** | User ID login (`@hisvo.auth`) + intl email |
| **Phone**       | India OTP at register + login         |

Turn both **Enabled**.

## 2. SMS region policy (fixes “region enabled” error)

[Authentication → Settings](https://console.firebase.google.com/project/hisvo-6241d/authentication/settings)

- Open **SMS region policy** (or “Phone” regional settings).
- Choose **Allow** (recommended) or add **India (IN)** to the allow list.
- Save.

Without this, Firebase blocks SMS to `+91` numbers even when Phone auth is enabled.

## 3. Android SHA fingerprints (fixes reCAPTCHA / app-not-authorized)

[Project settings → Your apps → Android `com.hisvo.hisvo`](https://console.firebase.google.com/project/hisvo-6241d/settings/general)

Add **both** debug and release SHA-1 and SHA-256.

### Debug keystore (this machine)

```
SHA1:   02:9A:60:BF:BF:60:58:07:1E:33:44:93:7B:4B:E9:29:E6:63:17:45
SHA256: 23:D2:65:B6:88:E3:7D:4F:6D:83:ED:57:D5:F7:6B:F3:9A:F9:EE:2D:72:F4:5B:B7:DF:50:E6:5E:74:F3:CA:E2
```

Regenerate locally:

```powershell
.\scripts\firebase-phone-auth-check.ps1
```

After adding SHA keys:

1. Download fresh **google-services.json**.
2. Replace `android/app/google-services.json`.
3. Rebuild the app (`flutter clean` then install).

A valid `google-services.json` usually contains non-empty `oauth_client` entries after SHA registration.

## 4. Billing (optional but recommended)

Phone Auth SMS may require the Firebase project on the **Blaze (pay as you go)** plan for production volume. Spark plan often works for testing with limits.

## 5. Verify on device

1. Rebuild APK / debug install after `google-services.json` update.
2. **Create account** → India → real `+91` mobile → OTP should arrive within ~30s.
3. **Login** → User ID + password → OTP to same number.
4. Toggle **Save login** → kill app → reopen → fields prefilled.

## 6. Run automated checks (app repo)

```powershell
D:\Hisvo\flutter.cmd test test/phone_auth_error_messages_test.dart
.\scripts\firebase-phone-auth-check.ps1
```

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| operation-not-allowed + region | SMS region policy → allow India |
| Provider disabled | Enable Phone in Sign-in method |
| app-not-authorized / captcha-check-failed | Add SHA-256, refresh google-services.json |
| too-many-requests (many OTP taps) | Wait **15–60 min** (Firebase quota); app also blocks **90s** between sends and **20 min** after Firebase throttle — **reinstall the app** to clear local cooldown only |
| OTP never arrives but “too many attempts” | Stop tapping Login; one attempt every 90s. Add a **test phone** in Console (below) for dev |

## 7. Test phone (no real SMS — recommended for your number)

[Phone provider → Phone numbers for testing](https://console.firebase.google.com/project/hisvo-6241d/authentication/providers) → open **Phone** → expand **Phone numbers for testing**:

| Phone number   | Verification code |
|----------------|-------------------|
| `+91 8743822882` | `123456` |

Click **Add**, then **Save**. In the app, when OTP is requested for that number, enter **123456** (no SMS is sent).

**Important:** The national number in the app must match exactly what is stored on the account (`+918743822882`).
| OTP never arrives | Try another number; check DND; confirm Blaze/quota |