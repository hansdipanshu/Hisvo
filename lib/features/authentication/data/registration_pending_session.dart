import 'country_dial_codes.dart';

enum RegistrationVerifyMode { phoneOtp, indianPhoneOtp, internationalEmail }

/// Holds registration fields between form → OTP / email verification.
class RegistrationPendingSession {
  const RegistrationPendingSession({
    required this.mode,
    required this.userId,
    required this.displayName,
    required this.password,
    required this.country,
    this.phoneE164,
    this.email,
    this.verificationId = '',
    this.resendToken,
  });

  final RegistrationVerifyMode mode;
  final String userId;
  final String displayName;
  final String password;
  final CountryDialCode country;
  final String? phoneE164;
  final String? email;
  final String verificationId;
  final int? resendToken;

  RegistrationPendingSession copyWith({String? verificationId, int? resendToken}) {
    return RegistrationPendingSession(
      mode: mode,
      userId: userId,
      displayName: displayName,
      password: password,
      country: country,
      phoneE164: phoneE164,
      email: email,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
    );
  }
}