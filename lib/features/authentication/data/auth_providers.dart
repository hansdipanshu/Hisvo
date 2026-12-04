import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import 'auth_repository.dart';
import 'password_recovery_session.dart';
import 'login_pending_session.dart';
import 'registration_pending_session.dart';

final firebaseFunctionsProvider = Provider<FirebaseFunctions>((ref) {
  return FirebaseFunctions.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firebaseDatabaseProvider),
    ref.watch(firebaseFunctionsProvider),
  );
});

final passwordRecoverySessionProvider = StateProvider<PasswordRecoverySession?>((ref) => null);

final registrationPendingSessionProvider = StateProvider<RegistrationPendingSession?>((ref) => null);

final loginPendingSessionProvider = StateProvider<LoginPendingSession?>((ref) => null);