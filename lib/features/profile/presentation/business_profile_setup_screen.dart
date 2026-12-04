import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';
import '../../company/data/company_providers.dart';
import '../../gst/data/gst_providers.dart';
import '../../gst/data/gst_search_repository.dart';
import '../../gst/data/gst_taxpayer_details.dart';
import '../../gst/data/gst_validator.dart';
import '../../gst/data/gstin_input_formatters.dart';
import '../data/business_profile_model.dart';
import '../data/pan_validator.dart';
import '../data/profile_completion.dart';
import '../data/profile_providers.dart';
import 'widgets/gst_details_card.dart';
import 'widgets/profile_completion_banner.dart';

class BusinessProfileSetupScreen extends ConsumerStatefulWidget {
  const BusinessProfileSetupScreen({super.key});

  @override
  ConsumerState<BusinessProfileSetupScreen> createState() => _BusinessProfileSetupScreenState();
}

class _BusinessProfileSetupScreenState extends ConsumerState<BusinessProfileSetupScreen> {
  final _displayName = TextEditingController();
  final _phone = TextEditingController();
  final _businessName = TextEditingController();
  final _gstin = TextEditingController();
  final _pan = TextEditingController();

  GstTaxpayerDetails? _verifiedGst;
  var _gstVerified = false;
  var _verifying = false;
  var _saving = false;
  var _hydrated = false;
  String? _gstInlineMessage;
  Color? _gstInlineColor;

  Timer? _gstDebounce;
  var _verifyGeneration = 0;

  @override
  void initState() {
    super.initState();
    _gstin.addListener(_scheduleGstAutoVerify);
  }

  void _hydrateFromProfile(BusinessProfile? profile) {
    if (profile == null || _hydrated) return;
    _hydrated = true;
    _gstin.removeListener(_scheduleGstAutoVerify);
    _displayName.text = profile.displayName == 'Account' ? '' : profile.displayName;
    _phone.text = profile.phone ?? '';
    _businessName.text = profile.businessName ?? '';
    if (profile.gstin != null) _gstin.text = profile.gstin!;
    if (profile.pan != null) _pan.text = profile.pan!;
    if (profile.gst != null) {
      _verifiedGst = profile.gst;
      _gstVerified = profile.gstVerified;
      if (profile.gstVerified) {
        _gstInlineMessage = 'Verified · ${profile.gst!.legalName}';
        _gstInlineColor = AppColors.success;
      }
    }
    _gstin.addListener(_scheduleGstAutoVerify);
  }

  @override
  void dispose() {
    _gstDebounce?.cancel();
    _gstin.removeListener(_scheduleGstAutoVerify);
    _displayName.dispose();
    _phone.dispose();
    _businessName.dispose();
    _gstin.dispose();
    _pan.dispose();
    super.dispose();
  }

  BusinessProfile _draftProfile() {
    return BusinessProfile(
      userId: null,
      displayName: _displayName.text,
      phone: _phone.text,
      businessName: _businessName.text,
      gstin: _gstVerified ? _gstin.text : null,
      gstVerified: _gstVerified,
      gst: _verifiedGst,
      pan: _pan.text,
    );
  }

  void _scheduleGstAutoVerify() {
    _gstDebounce?.cancel();
    final raw = _gstin.text;
    final normalized = normalizeGstin(raw);

    if (normalized != null && _gstVerified && _verifiedGst?.gstin == normalized) {
      return;
    }

    if (_gstVerified && normalized != _verifiedGst?.gstin) {
      setState(() {
        _gstVerified = false;
        _verifiedGst = null;
      });
    }

    final hint = gstinTypingHint(raw);
    setState(() {
      _gstInlineMessage = hint;
      _gstInlineColor = hint == null
          ? null
          : hint.contains('Invalid')
              ? AppColors.warning
              : AppTextStyles.bodySecondary().color;
    });

    if (validateGstinInput(raw) != null) return;

    _gstDebounce = Timer(const Duration(milliseconds: 600), () {
      _verifyGst(silent: true);
    });
  }

  Future<void> _verifyGst({bool silent = false}) async {
    final err = validateGstinInput(_gstin.text);
    if (err != null) {
      if (!silent) _snack(err);
      setState(() {
        _gstInlineMessage = err;
        _gstInlineColor = AppColors.warning;
      });
      return;
    }

    final normalized = normalizeGstin(_gstin.text)!;
    if (_gstVerified && _verifiedGst?.gstin == normalized) return;

    final generation = ++_verifyGeneration;
    setState(() {
      _verifying = true;
      _gstVerified = false;
      _verifiedGst = null;
      _gstInlineMessage = 'Verifying with GSTN…';
      _gstInlineColor = AppColors.primary;
    });

    try {
      final details = await ref.read(gstSearchRepositoryProvider).searchGstin(normalized);
      if (!mounted || generation != _verifyGeneration) return;
      setState(() {
        _verifiedGst = details;
        _gstVerified = true;
        _gstin.text = details.gstin;
        _gstInlineMessage = 'Verified · ${details.legalName}';
        _gstInlineColor = AppColors.success;
        if (_businessName.text.trim().isEmpty) {
          _businessName.text = details.tradeName ?? details.legalName;
        }
      });
      if (!silent) _snack('GSTIN verified — ${details.legalName}');
    } on GstSearchException catch (e) {
      if (!mounted || generation != _verifyGeneration) return;
      setState(() {
        _gstInlineMessage = e.message;
        _gstInlineColor = AppColors.warning;
      });
      if (!silent) _snack(e.message);
    } catch (_) {
      if (!mounted || generation != _verifyGeneration) return;
      const msg = 'Could not verify GSTIN. Check network or API setup.';
      setState(() {
        _gstInlineMessage = msg;
        _gstInlineColor = AppColors.warning;
      });
      if (!silent) _snack(msg);
    } finally {
      if (mounted && generation == _verifyGeneration) {
        setState(() => _verifying = false);
      }
    }
  }

  Future<void> _save() async {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      _snack('Sign in again to save profile.');
      return;
    }
    if (_displayName.text.trim().isEmpty) {
      _snack('Display name is required.');
      return;
    }
    final panErr = validatePanInput(_pan.text);
    if (panErr != null) {
      _snack(panErr);
      return;
    }
    if (!_gstVerified || _verifiedGst == null) {
      _snack('Enter a valid GSTIN and wait for verification.');
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(businessProfileRepositoryProvider).saveBusinessProfile(
            uid: uid,
            displayName: _displayName.text,
            phone: _phone.text,
            businessName: _businessName.text,
            pan: _pan.text,
            gst: _verifiedGst!,
            gstVerified: true,
          );
      if (!mounted) return;
      final complete = ProfileCompletion.isFullyComplete(_draftProfile());
      _snack(complete ? 'Profile complete!' : 'Profile saved — add missing fields for 100%.');
      context.go(complete ? AppRoutes.profileQr : AppRoutes.viewProfile);
    } catch (_) {
      _snack('Save failed — publish Firebase rules for publicProfiles.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(businessProfileProvider).valueOrNull;
    _hydrateFromProfile(profile);

    return FlowScaffold(
      title: 'Business profile',
      subtitle: 'GSTIN is verified automatically when you enter all 15 characters',
      bottom: PrimaryButton(
        label: _saving ? 'Saving…' : 'Save & get QR code',
        onPressed: _saving ? null : _save,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCompletionBanner(profile: _draftProfile()),
          const SizedBox(height: AppDimensions.lg),
          AppTextField(
            label: 'Display name',
            controller: _displayName,
            prefixIcon: const Icon(LucideIcons.user, size: 20),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Mobile',
            controller: _phone,
            keyboardType: TextInputType.phone,
            prefixIcon: const Icon(LucideIcons.phone, size: 20),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Business / trade name',
            controller: _businessName,
            prefixIcon: const Icon(LucideIcons.store, size: 20),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'PAN number',
            controller: _pan,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: const [UpperCaseTextFormatter()],
            maxLength: 10,
            prefixIcon: const Icon(LucideIcons.idCard, size: 20),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.lg),
          AppTextField(
            label: 'GST number (GSTIN)',
            controller: _gstin,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: const [GstinCharFormatter()],
            maxLength: 15,
            prefixIcon: const Icon(LucideIcons.fileBadge, size: 20),
          ),
          if (_verifying) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 3),
          ],
          if (_gstInlineMessage != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (_gstVerified)
                  const Icon(LucideIcons.circleCheck, size: 16, color: AppColors.success)
                else if (_verifying)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(LucideIcons.info, size: 16, color: _gstInlineColor ?? AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _gstInlineMessage!,
                    style: AppTextStyles.bodySecondary().copyWith(
                      fontSize: 12,
                      color: _gstInlineColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppDimensions.md),
          if (_verifiedGst != null) GstDetailsCard(details: _verifiedGst!, verified: _gstVerified),
        ],
      ),
    );
  }
}