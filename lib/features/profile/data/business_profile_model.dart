import '../../gst/data/gst_taxpayer_details.dart';

class BusinessProfile {
  const BusinessProfile({
    required this.userId,
    required this.displayName,
    this.phone,
    this.gstin,
    this.gstVerified = false,
    this.gst,
    this.profileComplete = false,
    this.businessName,
    this.pan,
  });

  final String? userId;
  final String displayName;
  final String? phone;
  final String? gstin;
  final bool gstVerified;
  final GstTaxpayerDetails? gst;
  final bool profileComplete;
  final String? businessName;
  final String? pan;

  String get publicLegalName => gst?.legalName ?? businessName ?? displayName;

  static BusinessProfile fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      return const BusinessProfile(userId: null, displayName: 'Account');
    }
    final gstMap = map['gst'];
    GstTaxpayerDetails? gst;
    if (gstMap is Map) {
      gst = GstTaxpayerDetails.fromJson(Map<String, dynamic>.from(gstMap));
    }
    return BusinessProfile(
      userId: map['userId']?.toString(),
      displayName: (map['displayName'] ?? 'Account').toString(),
      phone: map['phone']?.toString(),
      gstin: map['gstin']?.toString(),
      gstVerified: map['gstVerified'] == true,
      gst: gst,
      profileComplete: map['profileComplete'] == true,
      businessName: map['businessName']?.toString(),
      pan: map['pan']?.toString(),
    );
  }
}

class PublicProfile {
  const PublicProfile({
    required this.uid,
    required this.displayName,
    this.userId,
    this.gstin,
    this.legalName,
    this.tradeName,
    this.state,
    this.status,
    this.regDate,
  });

  final String uid;
  final String displayName;
  final String? userId;
  final String? gstin;
  final String? legalName;
  final String? tradeName;
  final String? state;
  final String? status;
  final String? regDate;

  static PublicProfile fromMap(String uid, Map<dynamic, dynamic>? map) {
    if (map == null) {
      return PublicProfile(uid: uid, displayName: 'HISVO user');
    }
    return PublicProfile(
      uid: uid,
      displayName: (map['displayName'] ?? 'HISVO user').toString(),
      userId: map['userId']?.toString(),
      gstin: map['gstin']?.toString(),
      legalName: map['legalName']?.toString(),
      tradeName: map['tradeName']?.toString(),
      state: map['state']?.toString(),
      status: map['status']?.toString(),
      regDate: map['regDate']?.toString(),
    );
  }
}