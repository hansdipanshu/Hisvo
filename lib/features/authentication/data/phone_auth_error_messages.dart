import 'package:firebase_auth/firebase_auth.dart';

/// Actionable messages for Firebase Phone Auth / OTP failures.
abstract final class PhoneAuthErrorMessages {
  static String userMessage(FirebaseAuthException e) {
    final raw = (e.message ?? '').toLowerCase();

    if (e.code == 'operation-not-allowed' ||
        raw.contains('sign-in provider is disabled') ||
        raw.contains('sms unable to be sent until this region')) {
      return 'SMS OTP could not be sent. Check your mobile number and try again in a few minutes.';
    }

    return switch (e.code) {
      'invalid-phone-number' => 'Invalid mobile number. Use a valid 10-digit Indian number.',
      'too-many-requests' => 'Too many OTP attempts. Wait a few minutes and try again.',
      'quota-exceeded' => 'SMS quota exceeded for today. Try again later or check Firebase billing.',
      'missing-phone-number' => 'Enter your mobile number.',
      'captcha-check-failed' || 'app-not-authorized' =>
        'This app build could not verify SMS. Reinstall the latest app and try again.',
      'network-request-failed' => 'No network. Check Wi‑Fi or mobile data.',
      _ => e.message ?? 'Could not send OTP (${e.code}).',
    };
  }

  static bool isConfigurationError(FirebaseAuthException e) {
    if (e.code == 'operation-not-allowed') return true;
    final raw = (e.message ?? '').toLowerCase();
    return raw.contains('region enabled') ||
        raw.contains('provider is disabled') ||
        e.code == 'app-not-authorized';
  }
}