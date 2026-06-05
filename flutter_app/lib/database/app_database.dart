import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// ── Tables ────────────────────────────────────────────────────────────────────

class CachedLevels extends Table {
  IntColumn get id => integer()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedWords extends Table {
  IntColumn get id => integer()();
  IntColumn get levelId => integer()();
  TextColumn get englishText => text()();
  TextColumn get kurdishText => text()();
  TextColumn get phonetic => text().nullable()();
  TextColumn get partOfSpeech => text().nullable()();
  TextColumn get englishExample => text().nullable()();
  TextColumn get kurdishExample => text().nullable()();
  TextColumn get mediaType => text().withDefault(const Constant('none'))();
  TextColumn get videoUrl => text().nullable()();
  TextColumn get audioUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedProgress extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  IntColumn get wordId => integer()();
  TextColumn get status => text().withDefault(const Constant('new'))();
  IntColumn get interval => integer().withDefault(const Constant(1))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReview => dateTime()();
  DateTimeColumn get lastReview => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Database ──────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [CachedLevels, CachedWords, CachedProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Levels
  Future<List<CachedLevel>> getAllLevels() => select(cachedLevels).get();

  Future<void> upsertLevel(CachedLevelsCompanion level) =>
      into(cachedLevels).insertOnConflictUpdate(level);

  // Words
  Future<List<CachedWord>> getWordsForLevel(int levelId) =>
      (select(cachedWords)..where((w) => w.levelId.equals(levelId))).get();

  Future<void> upsertWord(CachedWordsCompanion word) =>
      into(cachedWords).insertOnConflictUpdate(word);

  Future<void> upsertWords(List<CachedWordsCompanion> words) =>
      batch((b) => b.insertAllOnConflictUpdate(cachedWords, words));

  // Progress
  Future<List<CachedProgressData>> getDueProgress(int userId) {
    return (select(cachedProgress)
          ..where((p) => p.userId.equals(userId) & p.nextReview.isSmallerOrEqualValue(DateTime.now())))
        .get();
  }

  Future<void> upsertProgress(CachedProgressCompanion progress) =>
      into(cachedProgress).insertOnConflictUpdate(progress);
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'vocab.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
