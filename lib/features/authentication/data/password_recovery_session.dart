/// In-memory state between forgot-password → OTP → new password.
class PasswordRecoverySession {
  const PasswordRecoverySession({
    required this.userId,
    required this.phoneE164,
    required this.verificationId,
  });

  final String userId;
  final String phoneE164;
  final String verificationId;
}