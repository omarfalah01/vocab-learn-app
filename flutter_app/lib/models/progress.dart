import 'word.dart';

/// Spaced-repetition state for one word.
class UserProgress {
  final int id;
  final String userId;
  final int wordId;
  final String status;
  final int interval;
  final double easeFactor;
  final int repetitions;
  final DateTime nextReview;
  final DateTime? lastReview;

  const UserProgress({
    required this.id,
    required this.userId,
    required this.wordId,
    required this.status,
    required this.interval,
    required this.easeFactor,
    required this.repetitions,
    required this.nextReview,
    this.lastReview,
  });

  static DateTime? _date(Object? raw) =>
      raw == null ? null : DateTime.parse(raw as String);

  factory UserProgress.fromJson(Map<String, dynamic> json) => UserProgress(
        id: (json['id'] as num).toInt(),
        userId: json['userId'] as String,
        wordId: (json['wordId'] as num).toInt(),
        status: json['status'] as String,
        interval: (json['interval'] as num?)?.toInt() ?? 0,
        easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
        repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
        nextReview: _date(json['nextReview']) ?? DateTime.now(),
        lastReview: _date(json['lastReview']),
      );
}

class ReviewItem {
  final UserProgress progress;
  final Word word;

  const ReviewItem({required this.progress, required this.word});

  factory ReviewItem.fromJson(Map<String, dynamic> json) => ReviewItem(
        progress: UserProgress.fromJson(
            Map<String, dynamic>.from(json['progress'] as Map)),
        word: Word.fromJson(Map<String, dynamic>.from(json['word'] as Map)),
      );
}

class ProgressResponse {
  final UserProgress progress;
  final int xpGain;

  const ProgressResponse({required this.progress, required this.xpGain});

  factory ProgressResponse.fromJson(Map<String, dynamic> json) =>
      ProgressResponse(
        progress: UserProgress.fromJson(
            Map<String, dynamic>.from(json['progress'] as Map)),
        xpGain: (json['xpGain'] as num?)?.toInt() ?? 0,
      );
}

// Used to pass lesson results to the complete screen
class LessonResult {
  final int levelId;
  final int xpEarned;
  final int wordsLearned;
  final int totalWords;
  final double accuracy;
  final int stars;
  final int finalScore;
  final double averageSeconds;

  const LessonResult({
    required this.levelId,
    required this.xpEarned,
    required this.wordsLearned,
    required this.totalWords,
    required this.accuracy,
    this.stars = 0,
    this.finalScore = 0,
    this.averageSeconds = 0,
  });
}
