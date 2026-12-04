import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../company/data/company_providers.dart';
import 'business_profile_model.dart';
import 'business_profile_repository.dart';
import 'profile_completion.dart';

final businessProfileRepositoryProvider = Provider<BusinessProfileRepository>((ref) {
  return BusinessProfileRepository(ref.watch(firebaseDatabaseProvider));
});

final businessProfileProvider = StreamProvider<BusinessProfile>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) {
    return Stream.value(const BusinessProfile(userId: null, displayName: 'Account'));
  }
  return ref.watch(businessProfileRepositoryProvider).watchProfile(uid);
});

final publicProfileProvider = StreamProvider.family<PublicProfile?, String>((ref, uid) {
  return ref.watch(businessProfileRepositoryProvider).watchPublicProfile(uid);
});

final profileCompletionPercentProvider = Provider<int>((ref) {
  final profile = ref.watch(businessProfileProvider).valueOrNull;
  if (profile == null) return 0;
  return ProfileCompletion.percentFor(profile);
});