import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hisvo_auth_emails.dart';

class SavedLogin {
  const SavedLogin({required this.userId, this.password});

  final String userId;
  final String? password;
}

/// Stores User ID and password locally so Sign In can be filled again.
abstract final class SavedLoginStore {
  static const _userIdKey = 'hisvo.saved.user_id';
  static const _rememberKey = 'hisvo.saved.remember';
  static const _passwordKey = 'hisvo.saved.password';
  static const _passwordPrefsKey = 'hisvo.saved.password_prefs';

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<bool> readRememberEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberKey) ?? true;
  }

  static Future<SavedLogin?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_rememberKey) ?? true;
    if (!remember) return null;

    final userId = prefs.getString(_userIdKey);
    if (userId == null || userId.isEmpty) return null;

  String? password;
    try {
      password = await _secure.read(key: _passwordKey);
    } catch (_) {}
    password ??= prefs.getString(_passwordPrefsKey);
    return SavedLogin(userId: userId, password: password);
  }

  static Future<void> save({
    required String userId,
    required String password,
    bool remember = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final id = userId.contains('@')
        ? userId.trim().toLowerCase()
        : HisvoAuthEmails.normalizeUserId(userId);
    await prefs.setBool(_rememberKey, remember);

    if (!remember) {
      await clear();
      return;
    }

    await prefs.setString(_userIdKey, id);
    if (password.isEmpty) return;

    var secureOk = false;
    try {
      await _secure.write(key: _passwordKey, value: password);
      secureOk = true;
    } catch (_) {}

    if (!secureOk) {
      await prefs.setString(_passwordPrefsKey, password);
    } else {
      await prefs.remove(_passwordPrefsKey);
    }
  }

  static Future<void> setRememberEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberKey, value);
    if (!value) {
      try {
        await _secure.delete(key: _passwordKey);
      } catch (_) {}
      await prefs.remove(_passwordPrefsKey);
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_passwordPrefsKey);
    try {
      await _secure.delete(key: _passwordKey);
    } catch (_) {}
  }
}