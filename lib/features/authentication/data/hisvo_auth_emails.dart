/// Firebase Auth requires an email; users sign in with a HISVO User ID instead.
abstract final class HisvoAuthEmails {
  static const String _domain = 'hisvo.auth';

  static String forUserId(String userId) {
    final id = normalizeUserId(userId);
    if (id.isEmpty) return '';
    return '$id@$_domain';
  }

  static String normalizeUserId(String userId) {
    return userId.trim().toLowerCase();
  }

  /// Letters, digits, underscore; 3–24 chars.
  static String? validateUserId(String raw) {
    final id = normalizeUserId(raw);
    if (id.length < 3 || id.length > 24) {
      return 'User ID must be 3–24 characters.';
    }
    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(id)) {
      return 'Use letters, numbers, and underscore only.';
    }
    return null;
  }
}