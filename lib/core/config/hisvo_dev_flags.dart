/// **Temporary internal dev** — set `false` when re-enabling login/OTP.
///
/// When `true`:
/// - No welcome/login gate (app opens on dashboard)
/// - Saved User ID/password cleared on splash
/// - Auth routes redirect to home
const bool kHisvoBypassAuth = false;

/// Prefill login with the shared Firebase dev account (see `scripts/ensure-test-user.ps1`).
const bool kHisvoPrefillTestLogin = true;
const String kHisvoTestUserId = 'test';
/// Firebase Auth minimum length is 6 (cannot be literally `test`).
const String kHisvoTestPassword = 'test00';
const String kHisvoTestAuthEmail = 'test.account@hisvo-dev.app';