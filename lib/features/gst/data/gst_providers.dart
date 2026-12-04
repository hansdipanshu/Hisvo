import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gst_search_repository.dart';

final gstSearchRepositoryProvider = Provider<GstSearchRepository>((ref) {
  return GstSearchRepository();
});