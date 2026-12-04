import 'package:firebase_auth/firebase_auth.dart';

bool hisvoRequiresEmailVerification(User? user) {
  // Sign-in is User ID + password only; no inbox or SMS verification gate.
  return false;
}