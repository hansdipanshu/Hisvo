import 'dart:io';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../domain/invoice_models.dart';

class InvoicePdfBuilder {
  static final _dateFormat = DateFormat('dd MMM yyyy');

  static Future<({pw.Font regular, pw.Font bold})> _fonts(InvoicePdfFont font) async {
    switch (font) {
      case InvoicePdfFont.openSans:
        return (
          regular: await PdfGoogleFonts.openSansRegular(),
          bold: await PdfGoogleFonts.openSansBold(),
        );
      case InvoicePdfFont.roboto:
        return (
          regular: await PdfGoogleFonts.robotoRegular(),
          bold: await PdfGoogleFonts.robotoBold(),
        );
      case InvoicePdfFont.notoSans:
        return (
          regular: await PdfGoogleFonts.notoSansRegular(),
          bold: await PdfGoogleFonts.notoSansBold(),
        );
    }
  }

  static PdfPageFormat pageFormat(InvoicePaperSize size) {
    switch (size) {
      case InvoicePaperSize.a4:
        return PdfPageFormat.a4;
      case InvoicePaperSize.a5:
        return PdfPageFormat.a5;
      case InvoicePaperSize.thermal80:
        return const PdfPageFormat(226.77, 800, marginAll: 12);
    }
  }

  static Future<List<int>> buildBytes({
    required InvoiceDocumentData data,
    required InvoiceStyleSettings style,
  }) async {
    final doc = pw.Document();
    final loaded = await _fonts(style.pdfFont);
    final regular = loaded.regular;
    final bold = loaded.bold;
    final accent = PdfColor.fromInt(style.accentColor.value);
    final bodyColor = PdfColor.fromInt(style.bodyTextColor.value);
    final totals = data.totals;
    final money = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    pw.Widget? logo;
    final logoPath = style.logoFilePath;
    if (logoPath != null && File(logoPath).existsSync()) {
      final bytes = await File(logoPath).readAsBytes();
      logo = pw.Image(
        pw.MemoryImage(bytes),
        height: style.logoHeightPt,
        fit: pw.BoxFit.contain,
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat(style.paperSize),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (logo != null) ...[
                logo,
                pw.SizedBox(height: 8),
              ],
              pw.Text(
                data.companyName,
                style: pw.TextStyle(font: bold, fontSize: style.titleFontPt, color: accent),
              ),
              if (data.companyGstin != null && data.companyGstin!.trim().isNotEmpty)
                pw.Text(
                  'GSTIN: ${data.companyGstin}',
                  style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt, color: bodyColor),
                ),
              pw.SizedBox(height: 16),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TAX INVOICE',
                    style: pw.TextStyle(font: bold, fontSize: style.titleFontPt - 2, color: accent),
                  ),
                  pw.Text(
                    data.invoiceNumber,
                    style: pw.TextStyle(font: bold, fontSize: style.bodyFontPt + 1),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Date: ${_dateFormat.format(data.issuedAt)}',
                style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt),
              ),
              pw.SizedBox(height: 14),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Bill to', style: pw.TextStyle(font: bold, fontSize: style.bodyFontPt)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      data.customerName,
                      style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt + 1),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _cell('Description', bold, style.bodyFontPt),
                      _cell('Amount', bold, style.bodyFontPt, align: pw.TextAlign.right),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _cell('Goods / services', regular, style.bodyFontPt),
                      _cell(money.format(data.amount), regular, style.bodyFontPt, align: pw.TextAlign.right),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              if (style.showGstBreakdown) ...[
                _totalRow('Subtotal', money.format(totals.subtotal), regular, style.bodyFontPt),
                _totalRow(
                  'GST (${data.taxPercent.toStringAsFixed(data.taxPercent % 1 == 0 ? 0 : 1)}%)',
                  money.format(totals.taxAmount),
                  regular,
                  style.bodyFontPt,
                ),
              ],
              pw.Divider(color: PdfColors.grey400),
              _totalRow(
                'Grand total',
                money.format(totals.grandTotal),
                bold,
                style.bodyFontPt + 2,
                emphasis: true,
              ),
              if (data.notes != null && data.notes!.trim().isNotEmpty) ...[
                pw.SizedBox(height: 14),
                pw.Text('Notes', style: pw.TextStyle(font: bold, fontSize: style.bodyFontPt)),
                pw.Text(
                  data.notes!.trim(),
                  style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt, color: bodyColor),
                ),
              ],
              pw.Spacer(),
              pw.Text(
                style.footerNote,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt - 1, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Generated with HISVO',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: regular, fontSize: style.bodyFontPt - 2, color: PdfColors.grey500),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _cell(String text, pw.Font font, double size, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(text, textAlign: align, style: pw.TextStyle(font: font, fontSize: size)),
    );
  }

  static pw.Widget _totalRow(String label, String value, pw.Font font, double size, {bool emphasis = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: font, fontSize: size)),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: font,
              fontSize: size,
              color: emphasis ? PdfColors.black : null,
            ),
          ),
        ],
      ),
    );
  }
}