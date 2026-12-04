import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/primary_button.dart';

class InvoiceCreatedSheet extends StatelessWidget {
  const InvoiceCreatedSheet({
    super.key,
    required this.invoiceNumber,
    required this.pdfFile,
    required this.onDownloadAgain,
    required this.onShareWhatsApp,
  });

  final String invoiceNumber;
  final File pdfFile;
  final VoidCallback onDownloadAgain;
  final Future<void> Function() onShareWhatsApp;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Invoice ready', style: AppTextStyles.screenHeading()),
            const SizedBox(height: 6),
            Text(
              '$invoiceNumber saved. PDF is on your phone — share on WhatsApp or open from Downloads.',
              style: AppTextStyles.bodySecondary(),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Share on WhatsApp',
              onPressed: () async {
                await onShareWhatsApp();
              },
              expand: true,
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onDownloadAgain,
              icon: const Icon(LucideIcons.download, size: 18),
              label: const Text('Save PDF again (Downloads)'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> show(
    BuildContext context, {
    required String invoiceNumber,
    required File pdfFile,
    required VoidCallback onDownloadAgain,
    required Future<void> Function() onShareWhatsApp,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => InvoiceCreatedSheet(
        invoiceNumber: invoiceNumber,
        pdfFile: pdfFile,
        onDownloadAgain: onDownloadAgain,
        onShareWhatsApp: onShareWhatsApp,
      ),
    );
  }
}