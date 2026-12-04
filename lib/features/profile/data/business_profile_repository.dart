import 'package:firebase_database/firebase_database.dart';

import '../../gst/data/gst_taxpayer_details.dart';
import 'business_profile_model.dart';
import 'pan_validator.dart';
import 'profile_completion.dart';

class BusinessProfileRepository {
  BusinessProfileRepository(this._db);

  final FirebaseDatabase _db;

  DatabaseReference _userProfile(String uid) => _db.ref('users/$uid/profile');

  DatabaseReference _publicProfile(String uid) => _db.ref('publicProfiles/$uid');

  Stream<BusinessProfile> watchProfile(String uid) {
    return _userProfile(uid).onValue.map((event) {
      final val = event.snapshot.value;
      if (val is Map) {
        return BusinessProfile.fromMap(val);
      }
      return const BusinessProfile(userId: null, displayName: 'Account');
    });
  }

  Stream<PublicProfile?> watchPublicProfile(String uid) {
    return _publicProfile(uid).onValue.map((event) {
      if (!event.snapshot.exists) return null;
      final val = event.snapshot.value;
      if (val is Map) {
        return PublicProfile.fromMap(uid, val);
      }
      return null;
    });
  }

  Future<void> saveBusinessProfile({
    required String uid,
    required String displayName,
    String? phone,
    String? businessName,
    required String pan,
    required GstTaxpayerDetails gst,
    required bool gstVerified,
  }) async {
    final trimmedName = displayName.trim();
    final normalizedPan = normalizePan(pan) ?? '';

    final draft = BusinessProfile(
      userId: null,
      displayName: trimmedName,
      phone: phone?.trim(),
      businessName: businessName?.trim(),
      gstin: gst.gstin,
      gstVerified: gstVerified,
      gst: gst,
      pan: normalizedPan,
    );
    final complete = ProfileCompletion.isFullyComplete(draft);
    final completionPercent = ProfileCompletion.percentFor(draft);

    final updates = <String, dynamic>{
      'users/$uid/profile/displayName': trimmedName,
      if (phone != null && phone.trim().isNotEmpty) 'users/$uid/profile/phone': phone.trim(),
      if (businessName != null && businessName.trim().isNotEmpty) 'users/$uid/profile/businessName': businessName.trim(),
      'users/$uid/profile/pan': normalizedPan,
      'users/$uid/profile/gstin': gst.gstin,
      'users/$uid/profile/gstVerified': gstVerified,
      'users/$uid/profile/gst': gst.toJson(),
      'users/$uid/profile/profileComplete': complete,
      'users/$uid/profile/profileCompletionPercent': completionPercent,
      'users/$uid/profile/updatedAt': ServerValue.timestamp,
      'publicProfiles/$uid/displayName': trimmedName,
      'publicProfiles/$uid/gstin': gst.gstin,
      'publicProfiles/$uid/legalName': gst.legalName,
      if (gst.tradeName != null) 'publicProfiles/$uid/tradeName': gst.tradeName,
      if (gst.state != null) 'publicProfiles/$uid/state': gst.state,
      if (gst.status != null) 'publicProfiles/$uid/status': gst.status,
      if (gst.regDate != null) 'publicProfiles/$uid/regDate': gst.regDate,
      'publicProfiles/$uid/profileComplete': complete,
      'publicProfiles/$uid/updatedAt': ServerValue.timestamp,
    };

    final snap = await _userProfile(uid).child('userId').get();
    final userId = snap.value?.toString();
    if (userId != null && userId.isNotEmpty) {
      updates['publicProfiles/$uid/userId'] = userId;
    }

    await _db.ref().update(updates);
  }
}