import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../navigation/app_routes.dart';
import '../../company/data/company_providers.dart';
import 'auth_gate.dart';
import 'auth_providers.dart';
import 'auth_verification_policy.dart';
/// Opens the dashboard only after Firebase Auth session is active.
Future<void> completeAuthAndOpenDashboard({
  required WidgetRef ref,
  required BuildContext context,
  required String displayName,
}) async {
  final auth = ref.read(authRepositoryProvider);
  await auth.waitForSignedInUser();
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    throw FirebaseAuthException(
      code: 'session-missing',
      message: 'Could not start your session. Try signing in again.',
    );
  }

  await user.getIdToken(true);
  await HisvoAuthGate.instance.noteLoggedIn(user.uid);

  try {
    await ref.read(companyRepositoryProvider).ensureDefaultWorkspace(
          uid: user.uid,
          displayName: displayName,
        );
  } catch (_) {}

  if (!context.mounted) return;
  if (hisvoRequiresEmailVerification(user)) {
    context.go(AppRoutes.emailVerification);
    return;
  }
  context.go(AppRoutes.home);
}