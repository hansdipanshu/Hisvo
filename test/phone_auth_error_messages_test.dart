import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/phone_auth_error_messages.dart';

void main() {
  test('operation-not-allowed with region hint is configuration error', () {
    final e = FirebaseAuthException(
      code: 'operation-not-allowed',
      message:
          'SMS unable to be sent until this region enabled by the app developer.',
    );
    expect(PhoneAuthErrorMessages.isConfigurationError(e), isTrue);
    expect(PhoneAuthErrorMessages.userMessage(e), contains('SMS OTP'));
  });

  test('invalid-phone-number maps to friendly text', () {
    final e = FirebaseAuthException(code: 'invalid-phone-number');
    expect(PhoneAuthErrorMessages.userMessage(e), contains('Invalid mobile'));
  });
}