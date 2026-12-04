import '../../invoice/domain/invoice_models.dart';
import 'demo_companies.dart';

/// Legacy entry points — default demo is the first catalog company.
abstract final class DemoInvoiceSeed {
  static DemoCompany get primary => DemoCompanies.hisvoTraders;

  static String get companyName => primary.name;
  static String get legalName => primary.legalName;
  static String get gstin => primary.gstin;
  static String get pan => primary.pan;
  static String get address => primary.address;
  static String get phone => primary.phone;
  static String get email => primary.email;
  static String get sampleCustomer => primary.sampleCustomer;
  static String get sampleInvoiceNumber => primary.sampleInvoiceNumber;
  static double get sampleAmount => primary.sampleAmount;
  static double get sampleTaxPercent => primary.sampleTaxPercent;

  static InvoiceDocumentData sampleInvoiceDocument({
    DateTime? issuedAt,
    DemoCompany? company,
  }) {
    return (company ?? primary).sampleInvoice(issuedAt: issuedAt);
  }
}