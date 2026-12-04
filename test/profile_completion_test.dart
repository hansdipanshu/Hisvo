import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/gst/data/gst_taxpayer_details.dart';
import 'package:hisvo/features/profile/data/business_profile_model.dart';
import 'package:hisvo/features/profile/data/profile_completion.dart';

void main() {
  test('full profile scores 100%', () {
    final profile = BusinessProfile(
      userId: 'demo',
      displayName: 'Ourpixel',
      phone: '9876543210',
      businessName: 'HISVO Traders',
      pan: 'ABCDE1234F',
      gstin: '07AAAAA0000A1Z5',
      gstVerified: true,
      gst: const GstTaxpayerDetails(gstin: '07AAAAA0000A1Z5', legalName: 'Entity'),
    );
    expect(ProfileCompletion.percentFor(profile), 100);
    expect(ProfileCompletion.isFullyComplete(profile), isTrue);
  });

  test('missing pan reduces completion', () {
    final profile = BusinessProfile(
      userId: null,
      displayName: 'Name',
      phone: '9876543210',
      businessName: 'Biz',
      gstVerified: true,
      gstin: '07AAAAA0000A1Z5',
    );
    expect(ProfileCompletion.percentFor(profile), lessThan(100));
    expect(ProfileCompletion.missingLabels(profile), contains('PAN number'));
  });
}