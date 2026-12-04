import 'package:firebase_database/firebase_database.dart';

/// Writes invoices, purchases, products and parties to the active company in RTDB.
class BusinessWritesRepository {
  BusinessWritesRepository(this._database);

  final FirebaseDatabase _database;

  Future<String> saveSaleInvoice({
    required String companyId,
    required String customerName,
    required String reference,
    required double amount,
    required double taxPercent,
    String status = 'draft',
  }) async {
    final ref = _database.ref('companies/$companyId/transactions').push();
    await ref.set({
      'reference': reference.trim().isEmpty ? 'INV-${DateTime.now().millisecondsSinceEpoch}' : reference.trim(),
      'partyName': customerName.trim(),
      'amount': amount,
      'taxPercent': taxPercent,
      'type': 'sale',
      'status': status,
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }

  Future<String> savePurchaseBill({
    required String companyId,
    required String supplierName,
    required String billNo,
    required double amount,
  }) async {
    final ref = _database.ref('companies/$companyId/transactions').push();
    await ref.set({
      'reference': billNo.trim().isEmpty ? 'PB-${DateTime.now().millisecondsSinceEpoch}' : billNo.trim(),
      'partyName': supplierName.trim(),
      'amount': amount,
      'type': 'purchase',
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }

  Future<String> saveProduct({
    required String companyId,
    required String name,
    required String sku,
    required double salePrice,
    required double openingStock,
  }) async {
    final ref = _database.ref('companies/$companyId/products').push();
    await ref.set({
      'name': name.trim(),
      'sku': sku.trim(),
      'salePrice': salePrice,
      'openingStock': openingStock,
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }

  Future<String> saveCustomer({
    required String companyId,
    required String name,
    required String phone,
    String? email,
  }) async {
    final ref = _database.ref('companies/$companyId/customers').push();
    await ref.set({
      'name': name.trim(),
      'phone': phone.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }

  Future<String> recordPayment({
    required String companyId,
    required String partyName,
    required double amount,
    required String mode,
  }) async {
    final ref = _database.ref('companies/$companyId/transactions').push();
    await ref.set({
      'reference': 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      'partyName': partyName.trim(),
      'amount': amount,
      'type': 'payment',
      'status': 'paid',
      'paymentMode': mode,
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }
}