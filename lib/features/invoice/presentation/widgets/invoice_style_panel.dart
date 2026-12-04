import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/invoice_style_providers.dart';
import '../../domain/invoice_models.dart';

class InvoiceStylePanel extends ConsumerStatefulWidget {
  const InvoiceStylePanel({super.key});

  @override
  ConsumerState<InvoiceStylePanel> createState() => _InvoiceStylePanelState();
}

class _InvoiceStylePanelState extends ConsumerState<InvoiceStylePanel> {
  static const _accentPresets = <Color>[
    Color(0xFF1B4F9C),
    Color(0xFF0D9488),
    Color(0xFF7C3AED),
    Color(0xFFDC2626),
    Color(0xFF111827),
  ];

  late final TextEditingController _footer;

  @override
  void initState() {
    super.initState();
    _footer = TextEditingController(text: ref.read(invoiceStyleProvider).footerNote);
  }

  @override
  void dispose() {
    _footer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = ref.watch(invoiceStyleProvider);
    final notifier = ref.read(invoiceStyleProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Customize invoice', style: AppTextStyles.cardHeading()),
        const SizedBox(height: AppDimensions.sm),
        Text('Font family', style: AppTextStyles.label()),
        const SizedBox(height: 6),
        SegmentedButton<InvoicePdfFont>(
          segments: const [
            ButtonSegment(value: InvoicePdfFont.notoSans, label: Text('Noto')),
            ButtonSegment(value: InvoicePdfFont.openSans, label: Text('Open Sans')),
            ButtonSegment(value: InvoicePdfFont.roboto, label: Text('Roboto')),
          ],
          selected: {style.pdfFont},
          onSelectionChanged: (s) => notifier.patch((st) => st.copyWith(pdfFont: s.first)),
        ),
        const SizedBox(height: AppDimensions.md),
        Text('Paper size', style: AppTextStyles.label()),
        const SizedBox(height: 6),
        SegmentedButton<InvoicePaperSize>(
          segments: const [
            ButtonSegment(value: InvoicePaperSize.a4, label: Text('A4')),
            ButtonSegment(value: InvoicePaperSize.a5, label: Text('A5')),
            ButtonSegment(value: InvoicePaperSize.thermal80, label: Text('80mm')),
          ],
          selected: {style.paperSize},
          onSelectionChanged: (s) => notifier.patch((st) => st.copyWith(paperSize: s.first)),
        ),
        const SizedBox(height: AppDimensions.md),
        _slider(
          label: 'Title size',
          value: style.titleFontPt,
          min: 14,
          max: 28,
          onChanged: (v) => notifier.patch((st) => st.copyWith(titleFontPt: v)),
        ),
        _slider(
          label: 'Body size',
          value: style.bodyFontPt,
          min: 8,
          max: 16,
          onChanged: (v) => notifier.patch((st) => st.copyWith(bodyFontPt: v)),
        ),
        _slider(
          label: 'Logo height',
          value: style.logoHeightPt,
          min: 24,
          max: 96,
          onChanged: (v) => notifier.patch((st) => st.copyWith(logoHeightPt: v)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickLogo(notifier),
                icon: const Icon(LucideIcons.image, size: 18),
                label: Text(style.logoFilePath == null ? 'Upload logo / photo' : 'Change logo'),
              ),
            ),
            if (style.logoFilePath != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => notifier.patch((st) => st.copyWith(clearLogo: true)),
                icon: const Icon(LucideIcons.trash2, size: 20),
                tooltip: 'Remove logo',
              ),
            ],
          ],
        ),
        if (style.logoFilePath != null && File(style.logoFilePath!).existsSync()) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(style.logoFilePath!), height: 72, fit: BoxFit.contain),
          ),
        ],
        const SizedBox(height: AppDimensions.md),
        Text('Title colour', style: AppTextStyles.label()),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: _accentPresets.map((c) {
            final selected = style.accentColor.value == c.value;
            return GestureDetector(
              onTap: () => notifier.patch((st) => st.copyWith(accentColor: c)),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: c,
                child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimensions.md),
        Text('Body text colour', style: AppTextStyles.label()),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: [
            for (final c in const [
              Color(0xFF1F2937),
              Color(0xFF374151),
              Color(0xFF111827),
              Color(0xFF0F172A),
              Color(0xFF334155),
            ])
              GestureDetector(
                onTap: () => notifier.patch((st) => st.copyWith(bodyTextColor: c)),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: c,
                  child: style.bodyTextColor.value == c.value
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.md),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show GST breakdown on PDF'),
          value: style.showGstBreakdown,
          onChanged: (v) => notifier.patch((st) => st.copyWith(showGstBreakdown: v)),
        ),
        AppTextField(
          label: 'Footer note (PDF)',
          controller: _footer,
          onChanged: (v) => notifier.patch((st) => st.copyWith(footerNote: v)),
        ),
      ],
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label (${value.round()})', style: AppTextStyles.label()),
        Slider(value: value, min: min, max: max, divisions: (max - min).round(), onChanged: onChanged),
      ],
    );
  }

  Future<void> _pickLogo(InvoiceStyleNotifier notifier) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (file == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final dest = File('${dir.path}/invoice_logo_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(file.path).copy(dest.path);
    await notifier.patch((st) => st.copyWith(logoFilePath: dest.path));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logo added — it will appear on PDF and preview.')),
      );
    }
  }
}