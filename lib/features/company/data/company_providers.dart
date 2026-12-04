import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/data/current_user.dart';
import '../../../core/firebase/firebase_providers.dart';
import 'company_invoice_profile.dart';
import 'company_repository.dart';
import 'demo_companies.dart';

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepository(ref.watch(firebaseDatabaseProvider));
});

/// Active company when Firebase rules block RTDB (demo ids always work).
final localActiveCompanyIdProvider = StateProvider<String>(
  (ref) => DemoCompanies.hisvoTraders.id,
);

Future<void> setUserActiveCompany(
  WidgetRef ref, {
  required String uid,
  required String companyId,
}) async {
  ref.read(localActiveCompanyIdProvider.notifier).state = companyId;
  await ref.read(companyRepositoryProvider).setActiveCompany(uid, companyId);
}

final firebaseUserProvider = authStateChangesProvider;

final currentUserIdProvider = Provider<String?>((ref) {
  return readFirebaseUserId(ref);
});

final activeCompanyIdProvider = StreamProvider<String?>((ref) {
  final local = ref.watch(localActiveCompanyIdProvider);
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(local);
  return ref.watch(companyRepositoryProvider).watchActiveCompanyIdResilient(uid, local);
});

final userCompaniesProvider = StreamProvider<List<CompanySummary>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);
  return ref.watch(companyRepositoryProvider).watchUserCompanies(uid);
});

final activeCompanyNameProvider = StreamProvider<String?>((ref) {
  final companyId = ref.watch(activeCompanyIdProvider).valueOrNull;
  if (companyId == null) return Stream.value(null);
  final demo = DemoCompanies.byId(companyId);
  if (demo != null) return Stream.value(demo.name);
  return ref
      .watch(companyRepositoryProvider)
      .watchCompanyName(companyId)
      .handleError((_, __) => null);
});

final companyInvoiceProfileProvider = StreamProvider.family<CompanyInvoiceProfile?, String>((ref, companyId) {
  final demo = DemoCompanies.byId(companyId);
  if (demo != null) {
    return Stream.value(CompanyInvoiceProfile.fromDemo(demo));
  }
  return ref.watch(companyRepositoryProvider).watchCompanyInvoiceProfile(companyId);
});

final activeCompanyInvoiceProfileProvider = Provider<CompanyInvoiceProfile?>((ref) {
  final companyId = ref.watch(activeCompanyIdProvider).valueOrNull;
  if (companyId == null) {
    return CompanyInvoiceProfile.fromDemo(DemoCompanies.hisvoTraders);
  }
  final fromDb = ref.watch(companyInvoiceProfileProvider(companyId)).valueOrNull;
  if (fromDb != null) return fromDb;
  final demo = DemoCompanies.byId(companyId);
  if (demo != null) return CompanyInvoiceProfile.fromDemo(demo);
  return null;
});

final userDisplayNameProvider = Provider<String>((ref) {
  final user = readFirebaseUser(ref);
  if (user == null) return 'Account';
  if (user.displayName?.trim().isNotEmpty == true) {
    return user.displayName!.trim();
  }
  final email = user.email ?? '';
  if (email.endsWith('@hisvo.auth')) {
    return email.split('@').first;
  }
  return email.split('@').first.isNotEmpty ? email.split('@').first : 'Account';
});

final userPhotoUrlProvider = Provider<String?>((ref) {
  return readFirebaseUser(ref)?.photoURL;
});