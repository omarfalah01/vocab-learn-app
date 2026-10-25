import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_app/models/level.dart';
import 'package:vocab_app/models/progress.dart';
import 'package:vocab_app/models/section.dart';
import 'package:vocab_app/models/star_score.dart';
import 'package:vocab_app/models/word.dart';

void main() {
  group('Word.fromJson', () {
    test('reads every field', () {
      final word = Word.fromJson(const {
        'id': 1,
        'levelId': 2,
        'englishText': 'apple',
        'kurdishText': 'سێو',
        'phonetic': 'ˈæpəl',
        'partOfSpeech': 'noun',
        'englishExample': 'I ate an apple.',
        'kurdishExample': 'سێوێکم خوارد.',
        'mediaType': 'video',
        'videoUrl': 'https://example.com/a.mp4',
        'audioUrl': null,
      });

      expect(word.id, 1);
      expect(word.levelId, 2);
      expect(word.englishText, 'apple');
      expect(word.mediaType, MediaType.video);
      expect(word.videoUrl, 'https://example.com/a.mp4');
      expect(word.audioUrl, isNull);
    });

    test('defaults optional fields and tolerates unknown media types', () {
      final word = Word.fromJson(const {
        'id': 3,
        'levelId': 4,
        'englishText': 'run',
        'kurdishText': 'ڕاکردن',
        'mediaType': 'audio', // stored by the table but not in the enum
      });

      expect(word.mediaType, MediaType.none);
      expect(word.phonetic, isNull);
    });
  });

  test('Level.fromJson reads the aliased _count key', () {
    final level = Level.fromJson(const {
      'id': 7,
      'sectionId': 1,
      'code': 'A1',
      'name': 'Basics',
      'sortOrder': 1,
      'stars': 2,
      '_count': {'words': 12},
    });

    expect(level.stars, 2);
    expect(level.count?.words, 12);
  });

  test('Section.fromJson parses nested levels and defaults an absent list', () {
    final section = Section.fromJson(const {
      'id': 1,
      'slug': 'foundations',
      'title': 'Foundations',
      'sortOrder': 1,
      'levels': [
        {'id': 1, 'sectionId': 1, 'code': 'A1', 'name': 'Basics', 'sortOrder': 1},
      ],
    });

    expect(section.levels, hasLength(1));
    expect(section.levels.single.code, 'A1');

    final empty = Section.fromJson(const {
      'id': 2,
      'slug': 'travel',
      'title': 'Travel',
      'sortOrder': 2,
    });
    expect(empty.levels, isEmpty);
  });

  test('UserProgress.fromJson parses dates', () {
    final progress = UserProgress.fromJson(const {
      'id': 1,
      'userId': 'u1',
      'wordId': 5,
      'status': 'learning',
      'interval': 3,
      'easeFactor': 2.5,
      'repetitions': 1,
      'nextReview': '2026-01-02T03:04:05Z',
      'lastReview': null,
    });

    expect(progress.nextReview.toUtc().year, 2026);
    expect(progress.lastReview, isNull);
    expect(progress.easeFactor, 2.5);
  });

  group('StarScore', () {
    test('awards three stars for fast and accurate play', () {
      final score = StarScore.from(
        scoredTotal: 10,
        scoredCorrect: 10,
        averageSeconds: 5,
      );
      expect(score.stars, 3);
      expect(score.finalScoreRounded, 100);
    });

    test('credits a level with no answerable questions', () {
      final score = StarScore.from(
        scoredTotal: 0,
        scoredCorrect: 0,
        averageSeconds: 0,
      );
      expect(score.accuracy, 100);
      expect(score.stars, 3);
    });

    test('drops to one star when slow and mostly wrong', () {
      final score = StarScore.from(
        scoredTotal: 10,
        scoredCorrect: 3,
        averageSeconds: 20,
      );
      expect(score.stars, 1);
    });
  });
}
