import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/level.dart';
import '../models/section.dart';
import '../models/word.dart';
import '../models/exercise.dart';
import '../services/api_client.dart';

// Course content is static per session — these are deliberately NOT
// autoDispose, so navigating away and back never triggers a refetch.
final sectionsProvider = FutureProvider<List<Section>>((ref) {
  return ref.read(apiClientProvider).getSections();
});

final levelsProvider = FutureProvider<List<Level>>((ref) {
  return ref.read(apiClientProvider).getLevels();
});

final levelWordsProvider =
    FutureProvider.family<List<Word>, int>((ref, levelId) {
  return ref.read(apiClientProvider).getLevelWords(levelId);
});

final levelExercisesProvider =
    FutureProvider.family<List<Exercise>, int>((ref, levelId) {
  return ref.read(apiClientProvider).getLevelExercises(levelId);
});
