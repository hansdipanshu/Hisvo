import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prevents hammering Firebase Phone Auth (avoids too-many-requests loops).
abstract final class PhoneOtpSendGuard {
  static const _lastSendPrefix = 'hisvo_otp_last_';
  static const _blockUntilPrefix = 'hisvo_otp_block_';
  static const minIntervalSeconds = 90;
  static const firebaseBlockMinutes = 20;

  static String _norm(String phoneE164) => phoneE164.trim();

  static Future<void> ensureCanSend(String phoneE164) async {
    final phone = _norm(phoneE164);
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;

    final blockUntil = prefs.getInt('$_blockUntilPrefix$phone');
    if (blockUntil != null && now < blockUntil) {
      final secs = ((blockUntil - now) / 1000).ceil();
      final mins = (secs / 60).ceil();
      throw FirebaseAuthException(
        code: 'too-many-requests',
        message: mins > 1
            ? 'Too many OTP requests. Wait about $mins minutes, then try once.'
            : 'Too many OTP requests. Wait $secs seconds, then try once.',
      );
    }

    final last = prefs.getInt('$_lastSendPrefix$phone');
    if (last != null) {
      final elapsed = now - last;
      if (elapsed < minIntervalSeconds * 1000) {
        final wait = minIntervalSeconds - (elapsed ~/ 1000);
        throw FirebaseAuthException(
          code: 'too-many-requests',
          message: 'Please wait $wait seconds before requesting another OTP.',
        );
      }
    }
  }

  static Future<void> recordSent(String phoneE164) async {
    final phone = _norm(phoneE164);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_lastSendPrefix$phone', DateTime.now().millisecondsSinceEpoch);
  }

  static Future<void> recordFirebaseThrottle(String phoneE164) async {
    final phone = _norm(phoneE164);
    final prefs = await SharedPreferences.getInstance();
    final until = DateTime.now().add(const Duration(minutes: firebaseBlockMinutes)).millisecondsSinceEpoch;
    await prefs.setInt('$_blockUntilPrefix$phone', until);
  }

  static Future<int?> secondsUntilCanSend(String phoneE164) async {
    final phone = _norm(phoneE164);
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final blockUntil = prefs.getInt('$_blockUntilPrefix$phone');
    if (blockUntil != null && now < blockUntil) {
      return ((blockUntil - now) / 1000).ceil();
    }
    final last = prefs.getInt('$_lastSendPrefix$phone');
    if (last == null) return null;
    final elapsed = now - last;
    final remain = minIntervalSeconds * 1000 - elapsed;
    if (remain <= 0) return null;
    return (remain / 1000).ceil();
  }

  static Future<void> clearForPhone(String phoneE164) async {
    final phone = _norm(phoneE164);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_lastSendPrefix$phone');
    await prefs.remove('$_blockUntilPrefix$phone');
  }
}