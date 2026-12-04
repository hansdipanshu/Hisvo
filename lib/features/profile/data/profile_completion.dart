import 'pan_validator.dart';
import 'business_profile_model.dart';

class ProfileCompletion {
  const ProfileCompletion._();

  static const _weights = <String, double>{
    'displayName': 0.2,
    'phone': 0.2,
    'businessName': 0.15,
    'pan': 0.2,
    'gst': 0.25,
  };

  static int percentFor(BusinessProfile profile) {
    var score = 0.0;
    if (_hasDisplayName(profile)) score += _weights['displayName']!;
    if (_hasPhone(profile)) score += _weights['phone']!;
    if (_hasBusinessName(profile)) score += _weights['businessName']!;
    if (_hasPan(profile)) score += _weights['pan']!;
    if (profile.gstVerified && (profile.gstin?.isNotEmpty == true)) {
      score += _weights['gst']!;
    }
    return (score * 100).round().clamp(0, 100);
  }

  static bool isFullyComplete(BusinessProfile profile) => percentFor(profile) >= 100;

  static List<String> missingLabels(BusinessProfile profile) {
    final missing = <String>[];
    if (!_hasDisplayName(profile)) missing.add('Display name');
    if (!_hasPhone(profile)) missing.add('Mobile number');
    if (!_hasBusinessName(profile)) missing.add('Business name');
    if (!_hasPan(profile)) missing.add('PAN number');
    if (!profile.gstVerified) missing.add('Verified GSTIN');
    return missing;
  }

  static bool _hasDisplayName(BusinessProfile p) =>
      p.displayName.trim().isNotEmpty && p.displayName != 'Account';

  static bool _hasPhone(BusinessProfile p) {
    final digits = (p.phone ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10;
  }

  static bool _hasBusinessName(BusinessProfile p) => (p.businessName ?? '').trim().isNotEmpty;

  static bool _hasPan(BusinessProfile p) {
    final pan = normalizePan(p.pan ?? '');
    return pan != null && isValidPanFormat(pan);
  }
}