import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/phone_auth_error_messages.dart';
import '../../../navigation/app_routes.dart';

Future<void> showOtpFailureDialog(BuildContext context, FirebaseAuthException e) async {
  final isConfig = PhoneAuthErrorMessages.isConfigurationError(e);
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isConfig ? 'Firebase OTP सेटअप ज़रूरी' : 'OTP नहीं भेजा जा सका'),
      content: SingleChildScrollView(
        child: Text(
          isConfig
              ? 'Firebase अभी India (+91) पर SMS allow नहीं कर रहा। Console में Phone ON करें, '
                  'SMS region में India allow करें, SHA keys add करें।\n\n'
                  'विवरण:\n${e.message ?? e.code}'
              : PhoneAuthErrorMessages.userMessage(e),
        ),
      ),
      actions: [
        if (isConfig)
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push(AppRoutes.authSetupHelp);
            },
            child: const Text('सेटअप गाइड'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void handleOtpSendError(BuildContext context, FirebaseAuthException e, void Function(String) snack) {
  snack(PhoneAuthErrorMessages.userMessage(e));
  if (PhoneAuthErrorMessages.isConfigurationError(e)) {
    showOtpFailureDialog(context, e);
  }
}