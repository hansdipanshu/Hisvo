class GstTaxpayerDetails {
  const GstTaxpayerDetails({
    required this.gstin,
    required this.legalName,
    this.tradeName,
    this.state,
    this.regDate,
    this.status,
  });

  final String gstin;
  final String legalName;
  final String? tradeName;
  final String? state;
  final String? regDate;
  final String? status;

  bool get isActive {
    final s = status?.toLowerCase() ?? '';
    return s.contains('active') || s == 'act';
  }

  factory GstTaxpayerDetails.fromApiPayload(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map) {
      return GstTaxpayerDetails.fromDataMap(Map<String, dynamic>.from(data));
    }
  return GstTaxpayerDetails.fromDataMap(json);
  }

  factory GstTaxpayerDetails.fromDataMap(Map<String, dynamic> data) {
    String? pick(List<String> keys) {
      for (final k in keys) {
        final v = data[k];
        if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
      }
      return null;
    }

    final gstin = pick(['gstin', 'GSTIN']) ?? '';
    final legal = pick(['legalName', 'lgnm', 'lgnm']) ?? '';
    return GstTaxpayerDetails(
      gstin: gstin,
      legalName: legal.isNotEmpty ? legal : 'Registered taxpayer',
      tradeName: pick(['tradeName', 'tradeNam', 'trdnm']),
      state: pick(['state', 'stj', 'stjCd']),
      regDate: pick(['regDate', 'rgdt', 'registrationDate']),
      status: pick(['sts', 'status', 'gstinStatus']),
    );
  }

  Map<String, dynamic> toJson() => {
        'gstin': gstin,
        'legalName': legalName,
        if (tradeName != null) 'tradeName': tradeName,
        if (state != null) 'state': state,
        if (regDate != null) 'regDate': regDate,
        if (status != null) 'status': status,
      };

  factory GstTaxpayerDetails.fromJson(Map<String, dynamic> json) {
    return GstTaxpayerDetails(
      gstin: (json['gstin'] ?? '').toString(),
      legalName: (json['legalName'] ?? '').toString(),
      tradeName: json['tradeName']?.toString(),
      state: json['state']?.toString(),
      regDate: json['regDate']?.toString(),
      status: json['status']?.toString(),
    );
  }
}