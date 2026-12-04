import '../../invoice/domain/invoice_models.dart';

/// Reference businesses for demo invoices (IDs are stable for Firebase seeding).
class DemoCompany {
  const DemoCompany({
    required this.id,
    required this.name,
    required this.legalName,
    required this.gstin,
    required this.pan,
    required this.address,
    required this.phone,
    required this.email,
    required this.sampleCustomer,
    required this.sampleInvoiceNumber,
    this.sampleAmount = 25000,
    this.sampleTaxPercent = 18,
  });

  final String id;
  final String name;
  final String legalName;
  final String gstin;
  final String pan;
  final String address;
  final String phone;
  final String email;
  final String sampleCustomer;
  final String sampleInvoiceNumber;
  final double sampleAmount;
  final double sampleTaxPercent;

  InvoiceDocumentData sampleInvoice({DateTime? issuedAt}) {
    return InvoiceDocumentData(
      invoiceNumber: sampleInvoiceNumber,
      customerName: sampleCustomer,
      companyName: legalName,
      companyGstin: gstin,
      amount: sampleAmount,
      taxPercent: sampleTaxPercent,
      issuedAt: issuedAt ?? DateTime.now(),
      notes: 'Sample tax invoice — $name (HISVO demo data).',
    );
  }

  Map<String, dynamic> toFirebaseMap(String ownerUid) => {
        'name': name,
        'legalName': legalName,
        'gstin': gstin,
        'pan': pan,
        'address': address,
        'phone': phone,
        'email': email,
        'isDemo': true,
        'demoSeeded': true,
        'ownerUid': ownerUid,
        'businessType': 'demo',
      };
}

abstract final class DemoCompanies {
  static const hisvoTraders = DemoCompany(
    id: 'demo_hisvo_traders',
    name: 'HISVO Demo Traders',
    legalName: 'HISVO Demo Traders Pvt Ltd',
    gstin: '29AABCU9603R1ZM',
    pan: 'AABCU9603R',
    address: '12, MG Road, Bengaluru, Karnataka — 560001',
    phone: '+91 98765 43210',
    email: 'billing@hisvo-demo.app',
    sampleCustomer: 'Metro Retail India',
    sampleInvoiceNumber: 'HDT-2026-001',
  );

  static const mumbaiSpice = DemoCompany(
    id: 'demo_mumbai_spice',
    name: 'Mumbai Spice Exports',
    legalName: 'Mumbai Spice Exports LLP',
    gstin: '27AAFCT1234M1Z5',
    pan: 'AAFCT1234M',
    address: '88, Andheri Kurla Road, Mumbai, Maharashtra — 400059',
    phone: '+91 98200 11223',
    email: 'accounts@mumbai-spice-demo.app',
    sampleCustomer: 'Global Foods FZE',
    sampleInvoiceNumber: 'MSE-2026-014',
    sampleAmount: 185000,
    sampleTaxPercent: 5,
  );

  static const delhiElectronics = DemoCompany(
    id: 'demo_delhi_electronics',
    name: 'Delhi Electronics Hub',
    legalName: 'Delhi Electronics Hub Pvt Ltd',
    gstin: '07AABCD5678E1Z2',
    pan: 'AABCD5678E',
    address: '45, Nehru Place, New Delhi — 110019',
    phone: '+91 98101 44556',
    email: 'sales@delhi-electronics-demo.app',
    sampleCustomer: 'Smart Home Retail',
    sampleInvoiceNumber: 'DEH-2026-088',
    sampleAmount: 42350,
    sampleTaxPercent: 18,
  );

  static const chennaiTextiles = DemoCompany(
    id: 'demo_chennai_textiles',
    name: 'Chennai Textile Mills',
    legalName: 'Chennai Textile Mills Pvt Ltd',
    gstin: '33AABCT9876K1Z8',
    pan: 'AABCT9876K',
    address: 'Plot 7, SIDCO Industrial Estate, Chennai, Tamil Nadu — 600032',
    phone: '+91 94440 77889',
    email: 'weaving@chennai-textiles-demo.app',
    sampleCustomer: 'South India Garments',
    sampleInvoiceNumber: 'CTM-2026-032',
    sampleAmount: 96780,
    sampleTaxPercent: 12,
  );

  static const all = [
    hisvoTraders,
    mumbaiSpice,
    delhiElectronics,
    chennaiTextiles,
  ];

  static DemoCompany? byId(String? id) {
    if (id == null) return null;
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static bool isDemoId(String? id) => byId(id) != null;
}