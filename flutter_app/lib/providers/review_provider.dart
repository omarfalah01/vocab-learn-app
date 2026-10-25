import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/progress.dart';
import '../services/api_client.dart';

// Due-review sets are kept alive (not autoDispose) so switching to the Practice
// tab renders from cache instead of re-hitting the network every visit. They are
// explicitly invalidated when a lesson or a practice session finishes, which is
// the only time they can change.
final dueReviewsProvider = FutureProvider<List<ReviewItem>>((ref) {
  return ref.read(apiClientProvider).getDueReviews();
});

final meaningDueReviewsProvider = FutureProvider<List<ReviewItem>>((ref) {
  return ref.read(apiClientProvider).getDueReviews(puzzle: 'meaning');
});

final translationDueReviewsProvider = FutureProvider<List<ReviewItem>>((ref) {
  return ref.read(apiClientProvider).getDueReviews(puzzle: 'translation');
});

final reviewSessionProvider =
    AsyncNotifierProvider.autoDispose<ReviewSession, ReviewItem?>(
        ReviewSession.new);

class ReviewSession extends AutoDisposeAsyncNotifier<ReviewItem?> {
  late List<ReviewItem> _items;
  int _current = 0;
  int _totalXp = 0;
  final List<int> _ratings = [];

  @override
  Future<ReviewItem?> build() async {
    final items = await ref.watch(dueReviewsProvider.future);
    _items = items;
    _current = 0;
    return _items.isEmpty ? null : _items[0];
  }

  Future<void> rate(int rating) async {
    if (_items.isEmpty) return;
    final item = _items[_current];
    final response = await ref
        .read(apiClientProvider)
        .recordProgress(wordId: item.word.id, rating: rating);
    _totalXp += response.xpGain;
    _ratings.add(rating);
    _current++;
    if (_current < _items.length) {
      state = AsyncValue.data(_items[_current]);
    } else {
      state = const AsyncValue.data(null); // session done
    }
  }

  /// Maps puzzle result to SM-2 style ratings (again vs good).
  Future<void> submitAnswer(bool correct) => rate(correct ? 4 : 0);

  List<ReviewItem> get allItems => _items;

  int get totalCount => _items.length;

  double get sessionProgress =>
      _items.isEmpty ? 0 : (_current / _items.length).clamp(0.0, 1.0);

  int get totalXp => _totalXp;
  int get completedCount => _current;
  double get accuracy =>
      _ratings.isEmpty ? 0 : _ratings.where((r) => r >= 3).length / _ratings.length;
}
