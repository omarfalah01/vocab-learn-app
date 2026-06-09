import 'package:freezed_annotation/freezed_annotation.dart';
import 'word.dart';

part 'progress.freezed.dart';
part 'progress.g.dart';

@freezed
class UserProgress with _$UserProgress {
  const factory UserProgress({
    required int id,
    required int userId,
    required int wordId,
    required String status,
    required int interval,
    required double easeFactor,
    required int repetitions,
    required DateTime nextReview,
    DateTime? lastReview,
  }) = _UserProgress;

  factory UserProgress.fromJson(Map<String, dynamic> json) => _$UserProgressFromJson(json);
}

@freezed
class ReviewItem with _$ReviewItem {
  const factory ReviewItem({
    required UserProgress progress,
    required Word word,
  }) = _ReviewItem;

  factory ReviewItem.fromJson(Map<String, dynamic> json) => _$ReviewItemFromJson(json);
}

@freezed
class ProgressResponse with _$ProgressResponse {
  const factory ProgressResponse({
    required UserProgress progress,
    required int xpGain,
  }) = _ProgressResponse;

  factory ProgressResponse.fromJson(Map<String, dynamic> json) => _$ProgressResponseFromJson(json);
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
