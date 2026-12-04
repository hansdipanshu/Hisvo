import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier() : super(const []);

  void add(String title) {
    final next = [title, ...state.where((t) => t != title)];
    if (next.length > 8) {
      state = next.sublist(0, 8);
    } else {
      state = next;
    }
  }

  void clear() => state = const [];
}

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier();
});