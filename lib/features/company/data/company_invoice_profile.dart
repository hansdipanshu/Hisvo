import 'demo_companies.dart';

/// Billing identity on invoices (from Firebase company node or demo catalog).
class CompanyInvoiceProfile {
  const CompanyInvoiceProfile({
    required this.companyId,
    required this.displayName,
    required this.legalName,
    this.gstin,
    this.pan,
    this.address,
    this.phone,
    this.email,
    this.isDemo = false,
  });

  final String companyId;
  final String displayName;
  final String legalName;
  final String? gstin;
  final String? pan;
  final String? address;
  final String? phone;
  final String? email;
  final bool isDemo;

  factory CompanyInvoiceProfile.fromDemo(DemoCompany demo) {
    return CompanyInvoiceProfile(
      companyId: demo.id,
      displayName: demo.name,
      legalName: demo.legalName,
      gstin: demo.gstin,
      pan: demo.pan,
      address: demo.address,
      phone: demo.phone,
      email: demo.email,
      isDemo: true,
    );
  }

  factory CompanyInvoiceProfile.fromFirebase(String companyId, Map<dynamic, dynamic>? map) {
    if (map == null || map.isEmpty) {
      final demo = DemoCompanies.byId(companyId);
      if (demo != null) return CompanyInvoiceProfile.fromDemo(demo);
      return CompanyInvoiceProfile(
        companyId: companyId,
        displayName: 'Company',
        legalName: 'Company',
      );
    }

    final catalog = DemoCompanies.byId(companyId);
    final name = map['name']?.toString() ?? catalog?.name ?? 'Company';
    final legal = map['legalName']?.toString() ?? catalog?.legalName ?? name;
    final isDemo = map['isDemo'] == true || catalog != null;

    String? pick(String? v, String? fallback) {
      final t = v?.trim();
      if (t != null && t.isNotEmpty) return t;
      return fallback;
    }

    return CompanyInvoiceProfile(
      companyId: companyId,
      displayName: name,
      legalName: legal,
      gstin: pick(map['gstin']?.toString(), catalog?.gstin),
      pan: pick(map['pan']?.toString(), catalog?.pan),
      address: pick(map['address']?.toString(), catalog?.address),
      phone: pick(map['phone']?.toString(), catalog?.phone),
      email: pick(map['email']?.toString(), catalog?.email),
      isDemo: isDemo,
    );
  }
}