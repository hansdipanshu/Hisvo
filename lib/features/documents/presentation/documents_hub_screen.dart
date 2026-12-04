import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../company/data/company_providers.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/data/profile_qr_codec.dart';

enum _DocStatus { pending, approved, correction }

class _DocItem {
  _DocItem({
    required this.id,
    required this.name,
    required this.source,
    required this.updatedAt,
    this.status = _DocStatus.pending,
  });

  final String id;
  final String name;
  final String source;
  final DateTime updatedAt;
  _DocStatus status;
}

class DocumentsHubScreen extends ConsumerStatefulWidget {
  const DocumentsHubScreen({super.key});

  @override
  ConsumerState<DocumentsHubScreen> createState() => _DocumentsHubScreenState();
}

class _DocumentsHubScreenState extends ConsumerState<DocumentsHubScreen> {
  final _nameController = TextEditingController(text: 'Invoice_March.pdf');
  final _typeController = TextEditingController(text: 'Invoice');
  final _notesController = TextEditingController();

  final _picker = ImagePicker();
  XFile? _pickedFile;
  String? _previewPath;

  late List<_DocItem> _incoming;
  late List<_DocItem> _shared;
  late List<_DocItem> _history;
  _DocItem? _selectedIncoming;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _incoming = [
      _DocItem(id: '1', name: 'GST return Q4', source: 'Vendor · ABC Traders', updatedAt: now.subtract(const Duration(hours: 2))),
      _DocItem(id: '2', name: 'Purchase order #882', source: 'Customer · Metro Retail', updatedAt: now.subtract(const Duration(days: 1))),
    ];
    _shared = [
      _DocItem(id: 's1', name: 'Shared ledger export', source: 'Shared with you', updatedAt: now.subtract(const Duration(days: 3))),
    ];
    _history = [
      _DocItem(id: 'h1', name: 'Company registration', source: 'Uploaded by you', updatedAt: now.subtract(const Duration(days: 30)), status: _DocStatus.approved),
      _DocItem(id: 'h2', name: 'PAN card scan', source: 'Uploaded by you', updatedAt: now.subtract(const Duration(days: 45)), status: _DocStatus.approved),
    ];
    _selectedIncoming = _incoming.isNotEmpty ? _incoming.first : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDocument() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;
    setState(() {
      _pickedFile = file;
      _previewPath = file.path;
      if (_nameController.text.isEmpty || _nameController.text == 'Invoice_March.pdf') {
        _nameController.text = file.name;
      }
    });
    _snack('File ready — review details and save below.');
  }

  void _saveUploaded() {
  if (_pickedFile == null) {
      _snack('Choose a file first (Upload section).');
      return;
    }
    final name = _nameController.text.trim().isEmpty ? _pickedFile!.name : _nameController.text.trim();
    final item = _DocItem(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      source: 'Uploaded by you',
      updatedAt: DateTime.now(),
      status: _DocStatus.approved,
    );
    setState(() {
      _history.insert(0, item);
      _pickedFile = null;
      _previewPath = null;
    });
    _snack('Document saved to history (demo — connect storage later).');
  }

  void _setIncomingStatus(_DocStatus status) {
    final doc = _selectedIncoming;
    if (doc == null) return;
    setState(() {
      doc.status = status;
      if (status == _DocStatus.approved) {
        _history.insert(
          0,
          _DocItem(
            id: 'a-${doc.id}',
            name: doc.name,
            source: '${doc.source} · approved',
            updatedAt: DateTime.now(),
            status: _DocStatus.approved,
          ),
        );
        _incoming.removeWhere((d) => d.id == doc.id);
        _selectedIncoming = _incoming.isNotEmpty ? _incoming.first : null;
      }
    });
    final label = switch (status) {
      _DocStatus.approved => 'Approved and moved to history.',
      _DocStatus.correction => 'Correction requested — sender notified (demo).',
      _ => 'Marked pending.',
    };
    _snack(label);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUserIdProvider);
    final profile = ref.watch(businessProfileProvider).valueOrNull;
    final qrPayload = uid == null ? null : ProfileQrCodec.encode(uid);
    final qrName = profile?.publicLegalName ?? profile?.displayName ?? 'Business';

    return FlowScaffold(
      title: 'Document Dashboard',
      subtitle: 'Document Management',
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppDimensions.xxl),
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(LucideIcons.folderOpen, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('All document tools', style: AppTextStyles.cardHeading()),
                      const SizedBox(height: 4),
                      Text(
                        'Upload, review, approve, share, and history — on this screen.',
                        style: AppTextStyles.bodySecondary(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Upload document'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickDocument,
                  icon: const Icon(LucideIcons.fileUp, size: 18),
                  label: Text(_pickedFile == null ? 'Choose file from gallery' : 'Change file'),
                ),
                if (_pickedFile != null) ...[
                  const SizedBox(height: 8),
                  Text(_pickedFile!.name, style: AppTextStyles.label()),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Document preview'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: _previewPath == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.eye, size: 40, color: AppColors.secondaryText.withValues(alpha: 0.5)),
                            const SizedBox(height: 8),
                            Text('Preview appears after you pick a file', style: AppTextStyles.bodySecondary()),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(_previewPath!), fit: BoxFit.cover, width: double.infinity),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Document details'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            child: Column(
              children: [
                AppTextField(label: 'Document name', controller: _nameController, hint: 'e.g. Invoice_001.pdf'),
                const SizedBox(height: 12),
                AppTextField(label: 'Type', controller: _typeController, hint: 'Invoice, GST, Contract…'),
                const SizedBox(height: 12),
                AppTextField(label: 'Notes', controller: _notesController, hint: 'Optional notes'),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Save document', onPressed: _saveUploaded, expand: true),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Incoming documents'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final doc in _incoming) ...[
                  ListTile(
                    leading: const Icon(LucideIcons.inbox, color: AppColors.primary),
                    title: Text(doc.name, style: AppTextStyles.label()),
                    subtitle: Text('${doc.source} · ${_formatWhen(doc.updatedAt)}'),
                    selected: _selectedIncoming?.id == doc.id,
                    onTap: () => setState(() => _selectedIncoming = doc),
                  ),
                  if (doc != _incoming.last) const Divider(height: 1),
                ],
                if (_incoming.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('No pending incoming documents.', style: AppTextStyles.bodySecondary()),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Document approval'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _selectedIncoming == null
                      ? 'Select an incoming document above.'
                      : 'Review: ${_selectedIncoming!.name}',
                  style: AppTextStyles.label(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectedIncoming == null ? null : () => _setIncomingStatus(_DocStatus.correction),
                        icon: const Icon(LucideIcons.messageSquareWarning, size: 18),
                        label: const Text('Request correction'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Approve',
                        onPressed: _selectedIncoming == null ? null : () => _setIncomingStatus(_DocStatus.approved),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Business QR code'),
          const SizedBox(height: AppDimensions.sm),
          AppCard(
            child: Column(
              children: [
                Text(qrName, style: AppTextStyles.cardHeading(), textAlign: TextAlign.center),
                if (profile?.gstin != null)
                  Text(profile!.gstin!, style: AppTextStyles.bodySecondary()),
                const SizedBox(height: AppDimensions.md),
                if (qrPayload == null)
                  Text('Sign in to show your business QR.', style: AppTextStyles.bodySecondary())
                else
                  QrImageView(
                    data: qrPayload,
                    version: QrVersions.auto,
                    size: 160,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.primary),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Share this QR on invoices and document covers.',
                  style: AppTextStyles.bodySecondary(),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Shared documents'),
          const SizedBox(height: AppDimensions.sm),
          _DocListCard(items: _shared, icon: LucideIcons.share2, emptyLabel: 'No shared documents yet.'),
          const SizedBox(height: AppDimensions.lg),
          const SectionHeader(title: 'Document history'),
          const SizedBox(height: AppDimensions.sm),
          _DocListCard(items: _history, icon: LucideIcons.history, emptyLabel: 'No documents in history yet.'),
        ],
      ),
    );
  }

  static String _formatWhen(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _DocListCard extends StatelessWidget {
  const _DocListCard({
    required this.items,
    required this.icon,
    required this.emptyLabel,
  });

  final List<_DocItem> items;
  final IconData icon;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppCard(
        child: Text(emptyLabel, style: AppTextStyles.bodySecondary()),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final doc in items) ...[
            ListTile(
              leading: Icon(icon, color: AppColors.primary),
              title: Text(doc.name, style: AppTextStyles.label()),
              subtitle: Text('${doc.source} · ${_DocumentsHubScreenState._formatWhen(doc.updatedAt)}'),
              trailing: _statusChip(doc.status),
            ),
            if (doc != items.last) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Widget? _statusChip(_DocStatus status) {
    if (status == _DocStatus.approved) {
      return const Icon(LucideIcons.circleCheck, color: AppColors.success, size: 20);
    }
    if (status == _DocStatus.correction) {
      return const Icon(LucideIcons.circleAlert, color: AppColors.warning, size: 20);
    }
    return null;
  }
}