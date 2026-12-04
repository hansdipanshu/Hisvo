import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_providers.dart';
import '../../data/phone_auth_error_messages.dart';
import '../../data/phone_otp_send_guard.dart';

typedef OtpResendHandler = Future<void> Function(String verificationId, int? resendToken);

class OtpResendControl extends ConsumerStatefulWidget {
  const OtpResendControl({
    super.key,
    required this.phoneE164,
    required this.resendToken,
    required this.onResent,
  });

  final String phoneE164;
  final int? resendToken;
  final OtpResendHandler onResent;

  @override
  ConsumerState<OtpResendControl> createState() => _OtpResendControlState();
}

class _OtpResendControlState extends ConsumerState<OtpResendControl> {
  Timer? _timer;
  int? _waitSeconds;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _refreshWait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refreshWait() async {
    final secs = await PhoneOtpSendGuard.secondsUntilCanSend(widget.phoneE164);
    if (!mounted) return;
    setState(() => _waitSeconds = secs);
    _timer?.cancel();
    if (secs != null && secs > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
        final next = await PhoneOtpSendGuard.secondsUntilCanSend(widget.phoneE164);
        if (!mounted) return;
        setState(() => _waitSeconds = next);
        if (next == null || next <= 0) _timer?.cancel();
      });
    }
  }

  Future<void> _resend() async {
    if (_sending || (_waitSeconds ?? 0) > 0) return;
    setState(() => _sending = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      await auth.sendPhoneVerificationOtp(
        phoneE164: widget.phoneE164,
        forceResendingToken: widget.resendToken,
        codeSent: (verificationId, resendToken) async {
          await widget.onResent(verificationId, resendToken);
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New OTP sent.')),
        );
      }
      await _refreshWait();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PhoneAuthErrorMessages.userMessage(e))),
        );
      }
      await _refreshWait();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wait = _waitSeconds ?? 0;
    final disabled = _sending || wait > 0;
    return TextButton(
      onPressed: disabled ? null : _resend,
      child: Text(
        _sending
            ? 'Sending…'
            : wait > 0
                ? 'Resend OTP in ${wait}s'
                : 'Resend OTP',
      ),
    );
  }
}