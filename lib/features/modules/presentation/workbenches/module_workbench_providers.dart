import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/business_writes_repository.dart';

final businessWritesRepositoryProvider = Provider<BusinessWritesRepository>((ref) {
  return BusinessWritesRepository(ref.watch(firebaseDatabaseProvider));
});