import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';

/// Prefer the synchronous Firebase session; the stream can lag or briefly emit null.
User? readFirebaseUser(Ref ref) {
  final live = FirebaseAuth.instance.currentUser;
  if (live != null) return live;
  return ref.watch(authStateChangesProvider).valueOrNull;
}

String? readFirebaseUserId(Ref ref) => readFirebaseUser(ref)?.uid;