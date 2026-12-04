import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../core/config/hisvo_dev_flags.dart';
import 'auth_gate.dart';
import 'hisvo_auth_emails.dart';
import 'saved_login_store.dart';
import 'login_pending_session.dart';
import 'phone_number_helper.dart';
import 'phone_otp_send_guard.dart';

class HisvoUsernameProfile {
  const HisvoUsernameProfile({
    required this.uid,
    required this.phoneE164,
    required this.displayName,
    required this.authEmail,
  });

  final String uid;
  final String phoneE164;
  final String displayName;
  /// Firebase Auth email used for password sign-in (real email or legacy @hisvo.auth).
  final String authEmail;
}

class AuthRepository {
  AuthRepository(this._auth, this._database, this._functions);

  final FirebaseAuth _auth;
  final FirebaseDatabase _database;
  final FirebaseFunctions _functions;

  Future<bool> isUserIdTaken(String userId) async {
    final uid = await _safeUsernameLookup(HisvoAuthEmails.normalizeUserId(userId));
    return uid != null;
  }

  /// Create Firebase account (email + password), link verified phone, save HISVO User ID.
  Future<void> completeIndianRegistrationWithPhoneOtp({
    required String userId,
    required String password,
    required String displayName,
    required String contactEmail,
    required String phoneE164,
    required String countryIso,
    required PhoneAuthCredential phoneCredential,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final email = contactEmail.trim().toLowerCase();
    final name = displayName.trim();

    User? user;
    var created = false;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      user = cred.user;
      created = true;
      await user!.linkWithCredential(phoneCredential);
      await user.updateDisplayName(name);
      await _persistRegistrationProfile(
        userId: id,
        uid: user.uid,
        phone: phoneE164,
        displayName: name,
        authEmail: email,
        contactEmail: email,
        countryIso: countryIso,
        verifyMethod: 'phone_otp',
        emailVerified: true,
      );
      await user.getIdToken(true);
      await HisvoAuthGate.instance.noteLoggedIn(user.uid);
      await _touchLoginProfile(userId: id, uid: user.uid);
      await SavedLoginStore.save(userId: id, password: password);
    } on FirebaseAuthException catch (e) {
      if (created && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      rethrow;
    } catch (e) {
      if (created && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      throw FirebaseAuthException(
        code: 'registration-failed',
        message: 'Registration could not be completed.',
      );
    }
  }

  /// Non-India: Firebase email + password; user must verify inbox.
  Future<void> registerWithEmailVerification({
    required String userId,
    required String email,
    required String password,
    required String displayName,
    required String countryIso,
    String? phoneE164,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final normalizedEmail = email.trim().toLowerCase();
    final name = displayName.trim();

    User? user;
    var created = false;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      user = cred.user;
      created = true;
      await user!.updateDisplayName(name);
      await user.sendEmailVerification();
      await _persistRegistrationProfile(
        userId: id,
        uid: user.uid,
        phone: phoneE164 ?? '',
        displayName: name,
        authEmail: normalizedEmail,
        countryIso: countryIso,
        verifyMethod: 'email_link',
        emailVerified: false,
      );
      await user.getIdToken(true);
      await HisvoAuthGate.instance.noteLoggedIn(user.uid);
      await _touchLoginProfile(userId: id, uid: user.uid);
      await SavedLoginStore.save(userId: normalizedEmail, password: password);
    } on FirebaseAuthException {
      if (created && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found', message: 'Sign in again.');
    }
    await user.sendEmailVerification();
  }

  Future<bool> reloadEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Checks User ID + password, signs out, returns registered mobile for login OTP.
  Future<({String uid, String phoneE164, String displayName})> validateUserIdPasswordForOtpLogin({
    required String userId,
    required String password,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final profile = await lookupUsername(id);
    if (profile == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No account found for this User ID. Tap Create account first.',
      );
    }
    final email = profile.authEmail;
    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
    final uid = cred.user?.uid;
    if (uid == null) {
      throw FirebaseAuthException(code: 'user-not-found', message: 'Sign in failed.');
    }
    await _auth.signOut();
    await HisvoAuthGate.instance.noteLoggedOut();

    final phone = profile.phoneE164;
    if (phone.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-phone',
        message: 'No verified mobile on this account. Use Forgot password or register again with OTP.',
      );
    }
    return (
      uid: uid,
      phoneE164: phone,
      displayName: profile.displayName,
    );
  }

  /// After login SMS OTP, opens session and saves credentials locally.
  Future<void> completeLoginWithPhoneOtp({
    required LoginPendingSession session,
    required PhoneAuthCredential phoneCredential,
  }) async {
    final cred = await _auth.signInWithCredential(phoneCredential);
    final uid = cred.user?.uid;
    if (uid == null || uid != session.expectedUid) {
      await _auth.signOut();
      await HisvoAuthGate.instance.noteLoggedOut();
      throw FirebaseAuthException(
        code: 'invalid-verification-code',
        message: 'OTP does not match this User ID.',
      );
    }
    await cred.user!.getIdToken(true);
    await _touchLoginProfile(userId: HisvoAuthEmails.normalizeUserId(session.loginId), uid: uid);
    await HisvoAuthGate.instance.noteLoggedIn(uid);
    await SavedLoginStore.save(
      userId: session.loginId,
      password: session.password,
      remember: session.rememberLogin,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
    bool rememberLogin = true,
  }) async {
    final normalized = email.trim().toLowerCase();
    final cred = await _auth.signInWithEmailAndPassword(email: normalized, password: password);
    final signedIn = cred.user ?? _auth.currentUser;
    if (signedIn == null) {
      throw FirebaseAuthException(code: 'user-not-found', message: 'Sign in failed.');
    }
    await signedIn.getIdToken(true);
    await _touchLoginProfileForAuthUser(signedIn);
    await HisvoAuthGate.instance.noteLoggedIn(signedIn.uid);
    await SavedLoginStore.save(userId: normalized, password: password, remember: rememberLogin);
  }

  Future<void> register({
    required String userId,
    required String password,
    required String displayName,
    required String mobile,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final email = HisvoAuthEmails.forUserId(id);
    final phone = PhoneNumberHelper.normalizeIndian(mobile);
    final name = displayName.trim();

    User? user;
    var createdAuthUser = false;

    try {
      try {
        final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
        user = cred.user;
        createdAuthUser = true;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'email-already-in-use') rethrow;
        await _auth.signInWithEmailAndPassword(email: email, password: password);
        user = _auth.currentUser;
        if (user == null) {
          throw FirebaseAuthException(
            code: 'wrong-password',
            message: 'This User ID exists with a different password. Sign in or use Forgot password.',
          );
        }
      }

      await user!.updateDisplayName(name);

      try {
        await _persistRegistrationProfile(
          userId: id,
          uid: user.uid,
          phone: phone,
          displayName: name,
          authEmail: email,
          countryIso: 'IN',
          verifyMethod: 'legacy',
          emailVerified: true,
        );
      } catch (e) {
        if (_isDatabasePermissionError(e)) {
          // Keep Firebase Auth session — user can still sign in and use the app.
          await user.getIdToken(true);
          await HisvoAuthGate.instance.noteLoggedIn(user.uid);
          await _touchLoginProfile(userId: id, uid: user.uid);
          await SavedLoginStore.save(userId: id, password: password);
          return;
        }
        rethrow;
      }
      await user.getIdToken(true);
      await HisvoAuthGate.instance.noteLoggedIn(user.uid);
      await _touchLoginProfile(userId: id, uid: user.uid);
      await SavedLoginStore.save(userId: id, password: password);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (createdAuthUser && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      throw FirebaseAuthException(
        code: 'registration-failed',
        message: 'Registration could not be completed. Check internet and try again.',
      );
    }
  }

  Future<String?> _safeUsernameLookup(String id) async {
    try {
      final snap = await _database.ref('usernames/$id/uid').get();
      if (!snap.exists) return null;
      return snap.value?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistRegistrationProfile({
    required String userId,
    required String uid,
    required String phone,
    required String displayName,
    required String authEmail,
    String? contactEmail,
    required String countryIso,
    required String verifyMethod,
    required bool emailVerified,
  }) async {
    final emailField = contactEmail ?? authEmail;
    await _database.ref().update({
      'usernames/$userId/uid': uid,
      'usernames/$userId/phone': phone,
      'usernames/$userId/displayName': displayName,
      'usernames/$userId/authEmail': authEmail,
      'usernames/$userId/email': emailField,
      'usernames/$userId/countryIso': countryIso,
      'usernames/$userId/verifyMethod': verifyMethod,
      'usernames/$userId/createdAt': ServerValue.timestamp,
      'users/$uid/profile/userId': userId,
      'users/$uid/profile/phone': phone,
      'users/$uid/profile/displayName': displayName,
      'users/$uid/profile/authEmail': authEmail,
      'users/$uid/profile/email': emailField,
      'users/$uid/profile/countryIso': countryIso,
      'users/$uid/profile/verifyMethod': verifyMethod,
      'users/$uid/profile/emailVerified': emailVerified,
      'users/$uid/profile/updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> _touchLoginProfileForAuthUser(User signedIn) async {
    final email = signedIn.email ?? '';
    if (email.endsWith('@hisvo.auth')) {
      await _touchLoginProfile(userId: email.split('@').first, uid: signedIn.uid);
      return;
    }
    try {
      final snap = await _database.ref('users/${signedIn.uid}/profile/userId').get();
      final userId = snap.value?.toString();
      if (userId != null && userId.isNotEmpty) {
        await _touchLoginProfile(userId: userId, uid: signedIn.uid);
      }
    } catch (_) {}
  }

  Future<void> _touchLoginProfile({
    required String userId,
    required String uid,
    String? authEmail,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final email = authEmail ?? HisvoAuthEmails.forUserId(id);
    try {
      await _database.ref().update({
        'users/$uid/profile/userId': id,
        'users/$uid/profile/authEmail': email,
        'users/$uid/profile/lastLoginAt': ServerValue.timestamp,
        'usernames/$id/uid': uid,
        'usernames/$id/authEmail': email,
        'usernames/$id/lastLoginAt': ServerValue.timestamp,
      });
    } catch (_) {}
  }

  bool _isDatabasePermissionError(Object e) {
    final text = e.toString().toLowerCase();
    return text.contains('permission denied') || text.contains('permission_denied');
  }

  /// User ID + password sign-in (no SMS OTP). Resolves Firebase email via RTDB or `@hisvo.auth`.
  Future<void> signInWithUserId({
    required String userId,
    required String password,
    bool rememberLogin = true,
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final profile = await lookupUsername(id);
    final email = _authEmailForUserId(id, profile);

    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final signedIn = cred.user ?? _auth.currentUser;
    if (signedIn == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in failed. Try again.',
      );
    }
    await signedIn.getIdToken(true);
    await _touchLoginProfile(userId: id, uid: signedIn.uid, authEmail: email);
    await HisvoAuthGate.instance.noteLoggedIn(signedIn.uid);
    await SavedLoginStore.save(
      userId: id,
      password: password,
      remember: rememberLogin,
    );
  }

  /// Create account with User ID, display name, contact email, and password (no phone OTP).
  Future<void> registerWithUserIdPassword({
    required String userId,
    required String password,
    required String displayName,
    required String contactEmail,
    String countryIso = 'IN',
  }) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final email = contactEmail.trim().toLowerCase();
    final name = displayName.trim();

    User? user;
    var created = false;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      user = cred.user;
      created = true;
      await user!.updateDisplayName(name);
      await _persistRegistrationProfile(
        userId: id,
        uid: user.uid,
        phone: '',
        displayName: name,
        authEmail: email,
        contactEmail: email,
        countryIso: countryIso,
        verifyMethod: 'password',
        emailVerified: true,
      );
      await user.getIdToken(true);
      await HisvoAuthGate.instance.noteLoggedIn(user.uid);
      await _touchLoginProfile(userId: id, uid: user.uid, authEmail: email);
      await SavedLoginStore.save(userId: id, password: password);
    } on FirebaseAuthException {
      if (created && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      rethrow;
    } catch (e) {
      if (created && user != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      throw FirebaseAuthException(
        code: 'registration-failed',
        message: 'Registration could not be completed.',
      );
    }
  }

  /// Sends Firebase password-reset email for the account linked to [userId].
  String _authEmailForUserId(String id, HisvoUsernameProfile? profile) {
    if (profile != null && profile.authEmail.isNotEmpty) return profile.authEmail;
    if (kHisvoPrefillTestLogin && id == kHisvoTestUserId) return kHisvoTestAuthEmail;
    return HisvoAuthEmails.forUserId(id);
  }

  Future<void> sendPasswordResetForUserId(String userId) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    final profile = await lookupUsername(id);
    final email = _authEmailForUserId(id, profile);
    if (email.endsWith('@hisvo.auth')) {
      throw FirebaseAuthException(
        code: 'invalid-email',
        message:
            'This account uses an older sign-in format. Create a new account or contact support.',
      );
    }
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await HisvoAuthGate.instance.noteLoggedOut();
    await _auth.signOut();
  }

  /// Waits for Firebase to restore a persisted session on cold start.
  Future<User?> waitForPersistedUser({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final live = _auth.currentUser;
      if (live != null) return live;
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    try {
      return await _auth.authStateChanges().firstWhere((u) => u != null).timeout(
            const Duration(seconds: 2),
          );
    } catch (_) {
      return _auth.currentUser;
    }
  }

  Future<void> waitForSignedInUser() async {
    if (_auth.currentUser != null) return;
    await _auth.authStateChanges().firstWhere((u) => u != null).timeout(
      const Duration(seconds: 8),
      onTimeout: () => throw FirebaseAuthException(
        code: 'timeout',
        message: 'Sign in timed out. Check your connection.',
      ),
    );
  }

  Future<HisvoUsernameProfile?> lookupUsername(String userId) async {
    final id = HisvoAuthEmails.normalizeUserId(userId);
    if (id.isEmpty) return null;
    try {
      final snap = await _database.ref('usernames/$id').get();
      if (!snap.exists || snap.value is! Map) return null;
      final map = Map<Object?, Object?>.from(snap.value! as Map);
      final uid = map['uid']?.toString();
      final phone = map['phone']?.toString() ?? '';
      if (uid == null) return null;
      final authEmail =
          map['authEmail']?.toString() ?? map['email']?.toString() ?? HisvoAuthEmails.forUserId(id);
      return HisvoUsernameProfile(
        uid: uid,
        phoneE164: phone,
        displayName: map['displayName']?.toString() ?? id,
        authEmail: authEmail,
      );
    } catch (_) {
      return null;
    }
  }

  /// Sends Firebase SMS OTP (throttled client-side to avoid too-many-requests).
  Future<void> sendPhoneVerificationOtp({
    required String phoneE164,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) codeSent,
    void Function(PhoneAuthCredential credential)? verificationCompleted,
  }) async {
    await PhoneOtpSendGuard.ensureCanSend(phoneE164);

    final done = Completer<void>();
    FirebaseAuthException? failure;

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      timeout: const Duration(seconds: 120),
      forceResendingToken: forceResendingToken,
      verificationCompleted: (credential) {
        verificationCompleted?.call(credential);
        if (!done.isCompleted) done.complete();
      },
      verificationFailed: (e) {
        failure = e;
        if (e.code == 'too-many-requests') {
          PhoneOtpSendGuard.recordFirebaseThrottle(phoneE164);
        }
        if (!done.isCompleted) done.complete();
      },
      codeSent: (verificationId, resendToken) async {
        await PhoneOtpSendGuard.recordSent(phoneE164);
        codeSent(verificationId, resendToken);
        if (!done.isCompleted) done.complete();
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    await done.future;
    if (failure != null) throw failure!;
  }

  Future<void> sendForgotPasswordOtp({
    required String phoneE164,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) codeSent,
    required void Function(FirebaseAuthException e) verificationFailed,
    void Function(PhoneAuthCredential credential)? verificationCompleted,
  }) async {
    try {
      await sendPhoneVerificationOtp(
        phoneE164: phoneE164,
        forceResendingToken: forceResendingToken,
        codeSent: codeSent,
        verificationCompleted: verificationCompleted,
      );
    } on FirebaseAuthException catch (e) {
      verificationFailed(e);
      rethrow;
    }
  }

  PhoneAuthCredential phoneCredential({
    required String verificationId,
    required String smsCode,
  }) {
    return PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
  }

  Future<void> signInWithPhoneCredential(PhoneAuthCredential credential) async {
    await _auth.signInWithCredential(credential);
  }

  Future<void> resetPasswordAfterPhoneOtp({
    required String userId,
    required String newPassword,
    required PhoneAuthCredential phoneCredential,
  }) async {
    await _auth.signInWithCredential(phoneCredential);
    final phoneToken = await _auth.currentUser!.getIdToken();
    await HisvoAuthGate.instance.noteLoggedOut();
    await _auth.signOut();

    try {
      await _functions.httpsCallable('resetHisvoPassword').call({
        'userId': HisvoAuthEmails.normalizeUserId(userId),
        'newPassword': newPassword,
        'phoneIdToken': phoneToken,
      });
    } on FirebaseFunctionsException catch (e) {
      throw FirebaseAuthException(
        code: e.code,
        message: e.message ?? 'Could not reset password. Deploy Firebase Functions (see functions/).',
      );
    }

    await signInWithUserId(userId: userId, password: newPassword);
  }
}