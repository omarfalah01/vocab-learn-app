import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/word.dart';
import '../models/progress.dart';
import '../services/api_client.dart';
import 'levels_provider.dart';

final lessonSessionProvider =
    AsyncNotifierProvider.autoDispose.family<LessonSession, Word?, int>(
        LessonSession.new);

class LessonSession extends AutoDisposeFamilyAsyncNotifier<Word?, int> {
  late List<Word> _words;
  int _current = 0;
  int _xpEarned = 0;
  int _correct = 0;

  @override
  Future<Word?> build(int levelId) async {
    _words = await ref.watch(levelWordsProvider(levelId).future);
    _current = 0;
    return _words.isEmpty ? null : _words[0];
  }

  List<Word> get words => _words;
  int get currentIndex => _current;
  int get total => _words.length;
  int get xpEarned => _xpEarned;

  Future<void> markKnown(bool correct) async {
    if (_words.isEmpty) return;
    final word = _words[_current];
    final rating = correct ? 4 : 1;
    try {
      final response = await ref
          .read(apiClientProvider)
          .recordProgress(wordId: word.id, rating: rating);
      _xpEarned += response.xpGain;
      if (correct) _correct++;
    } catch (_) {}
    _advance();
  }

  void _advance() {
    _current++;
    if (_current < _words.length) {
      state = AsyncValue.data(_words[_current]);
    } else {
      state = const AsyncValue.data(null);
    }
  }

  LessonResult result(int levelId) => LessonResult(
        levelId: levelId,
        xpEarned: _xpEarned,
        wordsLearned: _correct,
        totalWords: _words.length,
        accuracy: _words.isEmpty ? 0 : _correct / _words.length,
      );
}
