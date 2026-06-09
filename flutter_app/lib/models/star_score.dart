/// Result of scoring a finished level.
///
/// Only exercises that require an answer count toward the score
/// (multiple choice, fill in the blank, matching/ordering, typing). Video and
/// audio intro/reveal steps and "continue" tap-throughs are ignored — both for
/// accuracy and for the per-question time used by the speed score.
class StarScore {
  /// Number of scored (answerable) questions in the level.
  final int scoredTotal;

  /// How many of those were answered correctly on the first attempt.
  final int scoredCorrect;

  /// Average seconds spent on each scored question (first attempt).
  final double averageSeconds;

  /// 0–100 accuracy component.
  final double accuracy;

  /// 0–100 speed component.
  final double speed;

  /// 0–100 weighted final score.
  final double finalScore;

  /// Earned stars, 0–3.
  final int stars;

  const StarScore({
    required this.scoredTotal,
    required this.scoredCorrect,
    required this.averageSeconds,
    required this.accuracy,
    required this.speed,
    required this.finalScore,
    required this.stars,
  });

  /// Computes the score from raw level performance.
  ///
  /// Formula:
  /// - accuracy = correct / total * 100
  /// - speed    = avg < 7s → 100, < 10s → 80, else 40
  /// - final    = accuracy * 0.75 + speed * 0.25
  ///
  /// Stars: ≥85 → 3, ≥60 → 2, ≥1 → 1, else 0.
  factory StarScore.from({
    required int scoredTotal,
    required int scoredCorrect,
    required double averageSeconds,
  }) {
    // A level with no answerable questions (pure intro) is fully credited
    // on completion so it can still earn stars.
    final accuracy = scoredTotal == 0 ? 100.0 : (scoredCorrect / scoredTotal) * 100;

    final double speed;
    if (averageSeconds < 7) {
      speed = 100;
    } else if (averageSeconds < 10) {
      speed = 80;
    } else {
      speed = 40;
    }

    final finalScore = accuracy * 0.75 + speed * 0.25;

    int stars;
    if (finalScore >= 85) {
      stars = 3;
    } else if (finalScore >= 60) {
      stars = 2;
    } else if (finalScore >= 1) {
      stars = 1;
    } else {
      stars = 0;
    }

    return StarScore(
      scoredTotal: scoredTotal,
      scoredCorrect: scoredCorrect,
      averageSeconds: averageSeconds,
      accuracy: accuracy,
      speed: speed,
      finalScore: finalScore,
      stars: stars,
    );
  }

  int get finalScoreRounded => finalScore.round();
}
