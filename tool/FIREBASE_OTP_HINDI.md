# OTP नहीं आ रहा? (hisvo-6241d)

## समस्या क्या है?

स्क्रीन पर **operation not allowed** और **SMS unable to be sent until this region enabled** का मतलब:

- Firebase **आपके नंबर (+91 8743822882) पर SMS भेज ही नहीं रहा**
- यह **कोड की गलती नहीं** — **Firebase Console सेटिंग** incomplete है

हमने जाँचा: `android/app/google-services.json` में **`oauth_client` खाली** है → SHA keys Firebase में add नहीं हुईं।

## 10 मिनट में fix (क्रम से करें)

### 1) Phone + Email चालू

https://console.firebase.google.com/project/hisvo-6241d/authentication/providers

- **Phone** → Enable
- **Email/Password** → Enable

### 2) India region allow

Authentication → **Settings** → **SMS region policy** → **India (IN)** allow

### 3) SHA keys (Android)

Project settings → App **com.hisvo.hisvo** → Add fingerprint:

```
SHA1:   02:9A:60:BF:BF:60:58:07:1E:33:44:93:7B:4B:E9:29:E6:63:17:45
SHA256: 23:D2:65:B6:88:E3:7D:4F:6D:83:ED:57:D5:F7:6B:F3:9A:F9:EE:2D:72:F4:5B:B7:DF:50:E6:5E:74:F3:CA:E2
```

नया **google-services.json** download → `android/app/` में replace → `flutter clean` → app install

### 4) बिना SMS के तुरंत टेस्ट

Authentication → Phone → **Phone numbers for testing**

| Phone | Test code |
|-------|-----------|
| +918743822882 | 123456 |

App में register → OTP स्क्रीन पर **123456** डालें।

## सफल होने के बाद

1. Account बनेगा
2. **User ID + password फोन पर save** होगा
3. Logout के बाद **Sign in** से दोबारा login (India: password + OTP)

## App में गाइड

Create Account → **“OTP नहीं आ रहा? Firebase सेटअप गाइड”**

या: `.\scripts\firebase-phone-auth-check.ps1`