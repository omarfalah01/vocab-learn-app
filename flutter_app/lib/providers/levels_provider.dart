import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:drift/drift.dart' as drift;

import '../models/level.dart';
import '../models/word.dart';
import '../services/api_client.dart';
import '../database/app_database.dart';

part 'levels_provider.g.dart';

@riverpod
Future<List<Level>> levels(Ref ref) async {
  final api = ref.read(apiClientProvider);
  final db = ref.read(databaseProvider);

  try {
    final remote = await api.getLevels();
    // Cache to Drift
    for (final l in remote) {
      await db.upsertLevel(CachedLevelsCompanion.insert(
        id: l.id,
        code: l.code,
        name: l.name,
        sortOrder: l.sortOrder,
        wordCount: drift.Value(l.count?.words ?? 0),
      ));
    }
    return remote;
  } catch (_) {
    // Fall back to cache
    final cached = await db.getAllLevels();
    return cached
        .map((c) => Level(id: c.id, code: c.code, name: c.name, sortOrder: c.sortOrder))
        .toList();
  }
}

@riverpod
Future<List<Word>> levelWords(Ref ref, int levelId) async {
  final api = ref.read(apiClientProvider);
  final db = ref.read(databaseProvider);

  try {
    final remote = await api.getLevelWords(levelId);
    await db.upsertWords(remote.map((w) => CachedWordsCompanion.insert(
      id: w.id,
      levelId: w.levelId,
      englishText: w.englishText,
      kurdishText: w.kurdishText,
      phonetic: drift.Value(w.phonetic),
      partOfSpeech: drift.Value(w.partOfSpeech),
      englishExample: drift.Value(w.englishExample),
      kurdishExample: drift.Value(w.kurdishExample),
      mediaType: drift.Value(w.mediaType.name),
      videoUrl: drift.Value(w.videoUrl),
      audioUrl: drift.Value(w.audioUrl),
    )).toList());
    return remote;
  } catch (_) {
    final cached = await db.getWordsForLevel(levelId);
    return cached.map((c) => Word(
      id: c.id,
      levelId: c.levelId,
      englishText: c.englishText,
      kurdishText: c.kurdishText,
      phonetic: c.phonetic,
      partOfSpeech: c.partOfSpeech,
      englishExample: c.englishExample,
      kurdishExample: c.kurdishExample,
      mediaType: MediaType.values.firstWhere((m) => m.name == c.mediaType, orElse: () => MediaType.none),
      videoUrl: c.videoUrl,
      audioUrl: c.audioUrl,
    )).toList();
  }
}
