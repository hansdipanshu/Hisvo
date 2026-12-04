import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../navigation/app_routes.dart';
import '../data/profile_qr_codec.dart';

class ProfileScanScreen extends StatefulWidget {
  const ProfileScanScreen({super.key});

  @override
  State<ProfileScanScreen> createState() => _ProfileScanScreenState();
}

class _ProfileScanScreenState extends State<ProfileScanScreen> {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.normal);
  var _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final uid = ProfileQrCodec.parseUid(raw);
      if (uid == null) continue;
      _handled = true;
      _controller.stop();
      if (!mounted) return;
      context.push(AppRoutes.publicProfilePath(uid));
      return;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan profile QR')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Point at a HISVO profile QR code',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}