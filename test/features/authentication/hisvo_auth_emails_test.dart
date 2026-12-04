import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/hisvo_auth_emails.dart';

void main() {
  group('HisvoAuthEmails', () {
    test('normalizeUserId lowercases and trims', () {
      expect(HisvoAuthEmails.normalizeUserId('  Deep8228 '), 'deep8228');
    });

    test('forUserId maps to hisvo.auth email', () {
      expect(HisvoAuthEmails.forUserId('deep8228'), 'deep8228@hisvo.auth');
    });

    test('validateUserId accepts valid ids', () {
      expect(HisvoAuthEmails.validateUserId('hans_dipanshu'), isNull);
      expect(HisvoAuthEmails.validateUserId('user123'), isNull);
    });

    test('validateUserId rejects short or invalid chars', () {
      expect(HisvoAuthEmails.validateUserId('ab'), isNotNull);
      expect(HisvoAuthEmails.validateUserId('bad-id'), isNotNull);
    });
  });
}