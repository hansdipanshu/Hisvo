import 'package:shared_preferences/shared_preferences.dart';

/// Persists HISVO login across app restarts so navigation does not treat
/// brief Firebase nulls as logout.
abstract final class AuthSessionStore {
  static const _uidKey = 'hisvo.auth.session.uid';

  static Future<String?> readUid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_uidKey);
  }

  static Future<void> writeUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_uidKey, uid);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_uidKey);
  }
}