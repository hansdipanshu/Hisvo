class LoginPendingSession {
  const LoginPendingSession({
    required this.loginId,
    required this.password,
    required this.expectedUid,
    required this.phoneE164,
    required this.displayName,
    required this.rememberLogin,
    this.verificationId = '',
    this.resendToken,
  });

  final String loginId;
  final String password;
  final String expectedUid;
  final String phoneE164;
  final String displayName;
  final bool rememberLogin;
  final String verificationId;
  final int? resendToken;

  LoginPendingSession copyWith({String? verificationId, int? resendToken}) {
    return LoginPendingSession(
      loginId: loginId,
      password: password,
      expectedUid: expectedUid,
      phoneE164: phoneE164,
      displayName: displayName,
      rememberLogin: rememberLogin,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
    );
  }
}