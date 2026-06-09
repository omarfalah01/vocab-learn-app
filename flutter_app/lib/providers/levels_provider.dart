import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/level.dart';
import '../models/section.dart';
import '../models/word.dart';
import '../models/exercise.dart';
import '../services/api_client.dart';

part 'levels_provider.g.dart';

@riverpod
Future<List<Section>> sections(Ref ref) async {
  return ref.read(apiClientProvider).getSections();
}

@riverpod
Future<List<Level>> levels(Ref ref) async {
  return ref.read(apiClientProvider).getLevels();
}

@riverpod
Future<List<Word>> levelWords(Ref ref, int levelId) async {
  return ref.read(apiClientProvider).getLevelWords(levelId);
}

@riverpod
Future<List<Exercise>> levelExercises(Ref ref, int levelId) async {
  return ref.read(apiClientProvider).getLevelExercises(levelId);
}
