import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/invoice_models.dart';

class InvoiceLivePreview extends StatelessWidget {
  const InvoiceLivePreview({
    super.key,
    required this.data,
    required this.style,
  });

  final InvoiceDocumentData data;
  final InvoiceStyleSettings style;

  @override
  Widget build(BuildContext context) {
    final totals = data.totals;
    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final scale = switch (style.paperSize) {
      InvoicePaperSize.a4 => 1.0,
      InvoicePaperSize.a5 => 0.92,
      InvoicePaperSize.thermal80 => 0.85,
    };

    final logoPath = style.logoFilePath;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Live preview', style: AppTextStyles.label().copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            padding: EdgeInsets.all(12 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (logoPath != null && File(logoPath).existsSync())
                  Image.file(
                    File(logoPath),
                    height: style.logoHeightPt,
                    fit: BoxFit.contain,
                  ),
                if (logoPath != null && File(logoPath).existsSync()) const SizedBox(height: 8),
                Text(
                  data.companyName,
                  style: TextStyle(
                    fontSize: style.titleFontPt * 0.55,
                    fontWeight: FontWeight.w700,
                    color: style.accentColor,
                  ),
                ),
                Text(
                  data.invoiceNumber,
                  style: TextStyle(fontSize: style.bodyFontPt * 0.5, color: AppColors.secondaryText),
                ),
                const Divider(height: 20),
                Text(
                  'Bill to: ${data.customerName}',
                  style: TextStyle(fontSize: style.bodyFontPt * 0.52, color: style.bodyTextColor),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amount', style: TextStyle(fontSize: style.bodyFontPt * 0.5)),
                    Text(
                      money.format(totals.grandTotal),
                      style: TextStyle(
                        fontSize: style.bodyFontPt * 0.6,
                        fontWeight: FontWeight.bold,
                        color: style.accentColor,
                      ),
                    ),
                  ],
                ),
                if (style.showGstBreakdown) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Incl. GST ${data.taxPercent.toStringAsFixed(data.taxPercent % 1 == 0 ? 0 : 1)}% '
                    '(${money.format(totals.taxAmount)})',
                    style: TextStyle(fontSize: style.bodyFontPt * 0.45, color: AppColors.secondaryText),
                  ),
                ],
                if (style.footerNote.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    style.footerNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: style.bodyFontPt * 0.45, color: AppColors.secondaryText),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}