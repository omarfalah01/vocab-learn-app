import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/word.dart';
import '../services/api_client.dart';
import '../database/app_database.dart';

class WordsRepository {
  final ApiClient _api;
  final AppDatabase _db;

  WordsRepository(this._api, this._db);

  Future<List<Word>> getWords(int levelId) async {
    try {
      final remote = await _api.getLevelWords(levelId);
      await _db.upsertWords(remote.map((w) => CachedWordsCompanion.insert(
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
      return _fromCache(levelId);
    }
  }

  Future<List<Word>> _fromCache(int levelId) async {
    final rows = await _db.getWordsForLevel(levelId);
    return rows.map((c) => Word(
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

final wordsRepositoryProvider = Provider<WordsRepository>((ref) {
  return WordsRepository(ref.read(apiClientProvider), ref.read(databaseProvider));
});
