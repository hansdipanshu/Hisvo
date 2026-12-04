import 'package:firebase_database/firebase_database.dart';

import 'company_invoice_profile.dart';
import 'demo_companies.dart';

class CompanySummary {
  const CompanySummary({required this.id, required this.name, this.memberCount});

  final String id;
  final String name;
  final int? memberCount;
}

class CompanyRepository {
  CompanyRepository(this._database);

  final FirebaseDatabase _database;

  static List<CompanySummary> demoCompanySummaries() {
    return DemoCompanies.all
        .map((d) => CompanySummary(id: d.id, name: d.name))
        .toList();
  }

  List<CompanySummary> mergeWithDemoCompanies(List<CompanySummary> remote) {
    final byId = {for (final d in demoCompanySummaries()) d.id: d};
    for (final c in remote) {
      if (!DemoCompanies.isDemoId(c.id)) {
        byId[c.id] = c;
      }
    }
    final merged = byId.values.toList();
    merged.sort((a, b) => a.name.compareTo(b.name));
    return merged;
  }

  Stream<String?> watchActiveCompanyId(String uid) {
    return _database.ref('users/$uid/activeCompanyId').onValue.map((event) {
      final v = event.snapshot.value;
      if (v == null) return null;
      return v.toString();
    });
  }

  /// Emits [fallback] when Firebase is unavailable or active id is empty.
  Stream<String?> watchActiveCompanyIdResilient(String uid, String fallback) async* {
    yield fallback;
    try {
      await for (final event in _database.ref('users/$uid/activeCompanyId').onValue) {
        final v = event.snapshot.value;
        if (v == null || '$v'.isEmpty) {
          yield fallback;
        } else {
          yield v.toString();
        }
      }
    } catch (_) {
      yield fallback;
    }
  }

  Future<void> setActiveCompany(String uid, String companyId) async {
    try {
      await _database.ref('users/$uid/activeCompanyId').set(companyId);
    } catch (_) {}
  }

  Stream<List<CompanySummary>> watchUserCompanies(String uid) {
    return watchUserCompaniesResilient(uid);
  }

  Stream<List<CompanySummary>> watchUserCompaniesResilient(String uid) async* {
    final demos = mergeWithDemoCompanies(const []);
    yield demos;
    try {
      await for (final event in _database.ref('users/$uid/companies').onValue) {
        try {
          yield await _companiesFromUsersLinkSnapshot(event.snapshot);
        } catch (_) {
          yield demos;
        }
      }
    } catch (_) {
      yield demos;
    }
  }

  Future<List<CompanySummary>> _companiesFromUsersLinkSnapshot(DataSnapshot snapshot) async {
    final raw = snapshot.value;
    if (raw is! Map) return mergeWithDemoCompanies(const []);

    final ids = raw.keys.map((k) => k.toString()).toList();
    final remote = <CompanySummary>[];
    for (final id in ids) {
      if (DemoCompanies.isDemoId(id)) continue;
      String name = 'Company';
      try {
        final snap = await _database.ref('companies/$id').get();
        final data = snap.value;
        if (data is Map) {
          name = data['name']?.toString() ?? name;
        }
      } catch (_) {}
      remote.add(CompanySummary(id: id, name: name));
    }
    return mergeWithDemoCompanies(remote);
  }

  Stream<String?> watchCompanyName(String companyId) {
    return _database.ref('companies/$companyId/name').onValue.map((event) {
      final v = event.snapshot.value;
      return v?.toString();
    });
  }

  /// Creates or selects a workspace so new users can open the dashboard immediately.
  Future<void> ensureDefaultWorkspace({
    required String uid,
    required String displayName,
  }) async {
    final activeSnap = await _database.ref('users/$uid/activeCompanyId').get();
    if (activeSnap.exists && activeSnap.value != null && '$activeSnap.value'.isNotEmpty) {
      return;
    }

    final listSnap = await _database.ref('users/$uid/companies').get();
    if (listSnap.exists && listSnap.value is Map && (listSnap.value as Map).isNotEmpty) {
      final first = (listSnap.value as Map).keys.first.toString();
      await setActiveCompany(uid, first);
      return;
    }

    final label = displayName.trim().isEmpty ? 'My Business' : '${displayName.trim()} Workspace';
    await createCompany(uid: uid, name: label);
  }

  Stream<CompanyInvoiceProfile?> watchCompanyInvoiceProfile(String companyId) {
    return _database.ref('companies/$companyId').onValue.map((event) {
      final val = event.snapshot.value;
      if (val is Map) {
        return CompanyInvoiceProfile.fromFirebase(companyId, val);
      }
      final demo = DemoCompanies.byId(companyId);
      if (demo != null) return CompanyInvoiceProfile.fromDemo(demo);
      return null;
    });
  }

  /// Adds catalog demo companies to the user workspace (for invoice reference).
  Future<void> ensureDemoCompanies(String uid) async {
    try {
      for (final demo in DemoCompanies.all) {
        final linkRef = _database.ref('users/$uid/companies/${demo.id}');
        final linkSnap = await linkRef.get();
        final companyRef = _database.ref('companies/${demo.id}');
        if (!linkSnap.exists) {
          await companyRef.set({
            ...demo.toFirebaseMap(uid),
            'createdAt': ServerValue.timestamp,
          });
          await linkRef.set(true);
        } else {
          await companyRef.update(demo.toFirebaseMap(uid));
        }
      }

      final activeSnap = await _database.ref('users/$uid/activeCompanyId').get();
      final active = activeSnap.value?.toString();
      if (active == null || active.isEmpty) {
        await setActiveCompany(uid, DemoCompanies.hisvoTraders.id);
      }
    } catch (_) {}
  }

  @Deprecated('Use ensureDemoCompanies')
  Future<void> ensureDemoCompanyMetadata(String uid) => ensureDemoCompanies(uid);

  Future<String> createCompany({
    required String uid,
    required String name,
    String? businessType,
  }) async {
    final companyRef = _database.ref('companies').push();
    final id = companyRef.key!;
    await companyRef.set({
      'name': name.trim(),
      if (businessType != null && businessType.trim().isNotEmpty) 'businessType': businessType.trim(),
      'createdAt': ServerValue.timestamp,
      'ownerUid': uid,
    });
    await _database.ref('users/$uid/companies/$id').set(true);
    await _database.ref('users/$uid/activeCompanyId').set(id);
    return id;
  }
}