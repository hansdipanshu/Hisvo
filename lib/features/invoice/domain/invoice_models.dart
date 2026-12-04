import 'dart:ui';

enum InvoicePaperSize { a4, a5, thermal80 }

enum InvoicePdfFont { notoSans, openSans, roboto }

class InvoiceLineTotals {
  const InvoiceLineTotals({
    required this.subtotal,
    required this.taxAmount,
    required this.grandTotal,
  });

  final double subtotal;
  final double taxAmount;
  final double grandTotal;

  static InvoiceLineTotals fromAmount(double amount, double taxPercent) {
    final tax = amount * taxPercent / 100;
    return InvoiceLineTotals(
      subtotal: amount,
      taxAmount: tax,
      grandTotal: amount + tax,
    );
  }
}

class InvoiceDocumentData {
  const InvoiceDocumentData({
    required this.invoiceNumber,
    required this.customerName,
    required this.companyName,
    required this.amount,
    required this.taxPercent,
    required this.issuedAt,
    this.companyGstin,
    this.notes,
  });

  final String invoiceNumber;
  final String customerName;
  final String companyName;
  final String? companyGstin;
  final double amount;
  final double taxPercent;
  final DateTime issuedAt;
  final String? notes;

  InvoiceLineTotals get totals => InvoiceLineTotals.fromAmount(amount, taxPercent);
}

class InvoiceStyleSettings {
  const InvoiceStyleSettings({
    this.paperSize = InvoicePaperSize.a4,
    this.pdfFont = InvoicePdfFont.notoSans,
    this.titleFontPt = 20,
    this.bodyFontPt = 11,
    this.logoHeightPt = 48,
    this.logoFilePath,
    this.footerNote = 'Thank you for your business.',
    this.accentColor = const Color(0xFF1B4F9C),
    this.bodyTextColor = const Color(0xFF1F2937),
    this.showGstBreakdown = true,
  });

  final InvoicePaperSize paperSize;
  final InvoicePdfFont pdfFont;
  final double titleFontPt;
  final double bodyFontPt;
  final double logoHeightPt;
  final String? logoFilePath;
  final String footerNote;
  final Color accentColor;
  final Color bodyTextColor;
  final bool showGstBreakdown;

  InvoiceStyleSettings copyWith({
    InvoicePaperSize? paperSize,
    InvoicePdfFont? pdfFont,
    double? titleFontPt,
    double? bodyFontPt,
    double? logoHeightPt,
    String? logoFilePath,
    bool clearLogo = false,
    String? footerNote,
    Color? accentColor,
    Color? bodyTextColor,
    bool? showGstBreakdown,
  }) {
    return InvoiceStyleSettings(
      paperSize: paperSize ?? this.paperSize,
      pdfFont: pdfFont ?? this.pdfFont,
      titleFontPt: titleFontPt ?? this.titleFontPt,
      bodyFontPt: bodyFontPt ?? this.bodyFontPt,
      logoHeightPt: logoHeightPt ?? this.logoHeightPt,
      logoFilePath: clearLogo ? null : (logoFilePath ?? this.logoFilePath),
      footerNote: footerNote ?? this.footerNote,
      accentColor: accentColor ?? this.accentColor,
      bodyTextColor: bodyTextColor ?? this.bodyTextColor,
      showGstBreakdown: showGstBreakdown ?? this.showGstBreakdown,
    );
  }

  Map<String, Object?> toJson() => {
        'paperSize': paperSize.name,
        'pdfFont': pdfFont.name,
        'titleFontPt': titleFontPt,
        'bodyFontPt': bodyFontPt,
        'logoHeightPt': logoHeightPt,
        'logoFilePath': logoFilePath,
        'footerNote': footerNote,
        'accentColor': accentColor.value,
        'bodyTextColor': bodyTextColor.value,
        'showGstBreakdown': showGstBreakdown,
      };

  factory InvoiceStyleSettings.fromJson(Map<String, Object?> json) {
    final paper = InvoicePaperSize.values.asNameMap()[json['paperSize'] as String?] ?? InvoicePaperSize.a4;
    final font = InvoicePdfFont.values.asNameMap()[json['pdfFont'] as String?] ?? InvoicePdfFont.notoSans;
    return InvoiceStyleSettings(
      paperSize: paper,
      pdfFont: font,
      titleFontPt: (json['titleFontPt'] as num?)?.toDouble() ?? 20,
      bodyFontPt: (json['bodyFontPt'] as num?)?.toDouble() ?? 11,
      logoHeightPt: (json['logoHeightPt'] as num?)?.toDouble() ?? 48,
      logoFilePath: json['logoFilePath'] as String?,
      footerNote: json['footerNote'] as String? ?? 'Thank you for your business.',
      accentColor: Color((json['accentColor'] as int?) ?? 0xFF1B4F9C),
      bodyTextColor: Color((json['bodyTextColor'] as int?) ?? 0xFF1F2937),
      showGstBreakdown: json['showGstBreakdown'] as bool? ?? true,
    );
  }
}

int invoiceFormCompletionPercent({
  required bool hasCompany,
  required String customer,
  required String amountText,
  required String taxText,
}) {
  var score = 0.0;
  if (hasCompany) score += 15;
  if (customer.trim().isNotEmpty) score += 35;
  final amt = double.tryParse(amountText.trim());
  if (amt != null && amt > 0) score += 35;
  if (double.tryParse(taxText.trim()) != null) score += 15;
  return score.round().clamp(0, 100);
}