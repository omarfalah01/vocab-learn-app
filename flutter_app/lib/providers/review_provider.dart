import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/progress.dart';
import '../services/api_client.dart';

part 'review_provider.g.dart';

@riverpod
Future<List<ReviewItem>> dueReviews(Ref ref) async {
  return ref.read(apiClientProvider).getDueReviews();
}

@riverpod
Future<List<ReviewItem>> meaningDueReviews(Ref ref) async {
  return ref.read(apiClientProvider).getDueReviews(puzzle: 'meaning');
}

@riverpod
Future<List<ReviewItem>> translationDueReviews(Ref ref) async {
  return ref.read(apiClientProvider).getDueReviews(puzzle: 'translation');
}

@riverpod
class ReviewSession extends _$ReviewSession {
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
    final response = await ref.read(apiClientProvider).recordProgress(wordId: item.word.id, rating: rating);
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
  double get accuracy => _ratings.isEmpty ? 0 : _ratings.where((r) => r >= 3).length / _ratings.length;
}
