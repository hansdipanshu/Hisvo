import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_session_store.dart';

/// Session for routing: stays active until explicit sign-out unless Firebase
/// reports a signed-in user again. Does not auto-logout on transient auth null.
class HisvoAuthGate extends ChangeNotifier {
  HisvoAuthGate._();

  static final HisvoAuthGate instance = HisvoAuthGate._();

  StreamSubscription<User?>? _subscription;
  String? _persistedUid;
  bool _explicitSignOut = false;
  bool _bootstrapped = false;

  bool get isAuthenticated {
    if (_explicitSignOut) return false;
    final live = _liveUser();
    if (live != null) return true;
    return _persistedUid != null;
  }

  User? _liveUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> bootstrap(FirebaseAuth auth) async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    _persistedUid = await AuthSessionStore.readUid();
    _explicitSignOut = false;

    final current = auth.currentUser;
    if (current != null) {
      await _persistUid(current.uid);
    }

    _subscription ??= auth.authStateChanges().listen(_onAuthUser);
    notifyListeners();
  }

  void attach(FirebaseAuth auth) {
    unawaited(bootstrap(auth));
  }

  void _onAuthUser(User? user) {
    if (user != null) {
      _explicitSignOut = false;
      unawaited(_persistUid(user.uid));
      return;
    }

    if (_explicitSignOut) {
      _persistedUid = null;
      notifyListeners();
      return;
    }

    // Firebase emitted null while we still have a saved session — try reload once;
    // never clear persisted uid here (that caused dashboard → welcome logout).
    unawaited(_tryRecoverFirebaseSession());
  }

  Future<void> _tryRecoverFirebaseSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    try {
      await _liveUser()?.reload();
    } catch (_) {}
    final recovered = _liveUser();
    if (recovered != null) {
      await _persistUid(recovered.uid);
    }
  }

  Future<void> noteLoggedIn(String uid) async {
    _explicitSignOut = false;
    await _persistUid(uid);
  }

  Future<void> noteLoggedOut() async {
    _explicitSignOut = true;
    _persistedUid = null;
    await AuthSessionStore.clear();
    notifyListeners();
  }

  Future<void> _persistUid(String uid) async {
    _persistedUid = uid;
    await AuthSessionStore.writeUid(uid);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}