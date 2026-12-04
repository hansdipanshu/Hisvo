import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../company/data/company_providers.dart';
import 'dashboard_models.dart';
import 'dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(firebaseDatabaseProvider));
});

final dashboardSnapshotProvider = StreamProvider<DashboardSnapshot>((ref) {
  final companyId = ref.watch(activeCompanyIdProvider).valueOrNull;
  if (companyId == null || companyId.isEmpty) {
    return Stream.value(DashboardSnapshot.empty());
  }
  return ref.watch(dashboardRepositoryProvider).watchDashboard(companyId);
});