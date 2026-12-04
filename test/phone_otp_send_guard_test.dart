import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/phone_otp_send_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('blocks rapid resend within min interval', () async {
    const phone = '+918743822882';
    await PhoneOtpSendGuard.recordSent(phone);
    expect(
      () => PhoneOtpSendGuard.ensureCanSend(phone),
      throwsA(isA<FirebaseAuthException>().having((e) => e.code, 'code', 'too-many-requests')),
    );
  });

  test('clearForPhone allows send again', () async {
    const phone = '+918743822882';
    await PhoneOtpSendGuard.recordSent(phone);
    await PhoneOtpSendGuard.clearForPhone(phone);
    await PhoneOtpSendGuard.ensureCanSend(phone);
  });
}