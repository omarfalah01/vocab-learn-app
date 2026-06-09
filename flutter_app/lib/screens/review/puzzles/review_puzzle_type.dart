import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

enum ReviewPuzzleType {
  unscramble,
  pickEnglish,
  pickKurdish,
  trueOrFalse;

  static ReviewPuzzleType fromSlug(String slug) => switch (slug) {
        'unscramble' => ReviewPuzzleType.unscramble,
        'meaning' => ReviewPuzzleType.pickEnglish,
        'translation' => ReviewPuzzleType.pickKurdish,
        'true-false' => ReviewPuzzleType.trueOrFalse,
        _ => ReviewPuzzleType.unscramble,
      };
}

extension ReviewPuzzleTypeX on ReviewPuzzleType {
  String get slug => switch (this) {
        ReviewPuzzleType.unscramble => 'unscramble',
        ReviewPuzzleType.pickEnglish => 'meaning',
        ReviewPuzzleType.pickKurdish => 'translation',
        ReviewPuzzleType.trueOrFalse => 'true-false',
      };

  String get title => switch (this) {
        ReviewPuzzleType.unscramble => 'Unscramble',
        ReviewPuzzleType.pickEnglish => 'Meaning',
        ReviewPuzzleType.pickKurdish => 'Translation',
        ReviewPuzzleType.trueOrFalse => 'True or\nfalse',
      };

  String get subtitle => switch (this) {
        ReviewPuzzleType.unscramble => 'Type the word from\njumbled letters',
        ReviewPuzzleType.pickEnglish => 'Pick the correct\nEnglish word',
        ReviewPuzzleType.pickKurdish => 'Pick the correct\nKurdish word',
        ReviewPuzzleType.trueOrFalse => 'Is this translation\ncorrect?',
      };

  IconData get icon => switch (this) {
        ReviewPuzzleType.unscramble => Icons.text_fields_rounded,
        ReviewPuzzleType.pickEnglish => Icons.quiz_rounded,
        ReviewPuzzleType.pickKurdish => Icons.translate_rounded,
        ReviewPuzzleType.trueOrFalse => Icons.fact_check_rounded,
      };

  Color get accent => switch (this) {
        ReviewPuzzleType.unscramble => const Color(0xFF8B5A2B),
        ReviewPuzzleType.pickEnglish => const Color(0xFF4A90E2),
        ReviewPuzzleType.pickKurdish => const Color(0xFF9B59B6),
        ReviewPuzzleType.trueOrFalse => const Color(0xFFE67E22),
      };

  /// Gradient background for the practice hub card.
  List<Color> get cardGradient => switch (this) {
        ReviewPuzzleType.unscramble => const [Color(0xFFD4A574), Color(0xFF8B5A2B)],
        ReviewPuzzleType.pickEnglish => const [Color(0xFF4A90E2), Color(0xFF2D6BB3)],
        ReviewPuzzleType.pickKurdish => const [Color(0xFF9B59B6), Color(0xFF6C3A8E)],
        ReviewPuzzleType.trueOrFalse => const [Color(0xFFE88B3A), Color(0xFFC45E12)],
      };

  /// Optional illustration on the right side of the hub card.
  String? get imageAsset => switch (this) {
        ReviewPuzzleType.unscramble => 'assets/images/unscramble3.png',
        ReviewPuzzleType.pickEnglish => 'assets/images/meaning.png',
        ReviewPuzzleType.pickKurdish => 'assets/images/translate.png',
        ReviewPuzzleType.trueOrFalse => 'assets/images/trueorfalse.png',
      };

  /// Width of the art zone on the right side of the card.
  double get artWidth => switch (this) {
        ReviewPuzzleType.pickEnglish => 195,
        ReviewPuzzleType.pickKurdish => 195,
        ReviewPuzzleType.trueOrFalse => 195,
        _ => 175,
      };

  /// Horizontal nudge (positive = shift right).
  double get artOffsetX => switch (this) {
        ReviewPuzzleType.pickEnglish => 12,
        ReviewPuzzleType.pickKurdish => 6,
        ReviewPuzzleType.trueOrFalse => 4,
        _ => 0,
      };

  /// Focal alignment — negative X reveals more of the image's left side (where the word is).
  Alignment get artAlignment => switch (this) {
        ReviewPuzzleType.pickEnglish => const Alignment(-0.35, 1),
        ReviewPuzzleType.pickKurdish => const Alignment(-0.35, 1),
        ReviewPuzzleType.trueOrFalse => const Alignment(-0.2, 1),
        _ => Alignment.bottomRight,
      };

  /// Right padding so title + 2-line subtitle stay left of the illustration.
  double get textInsetRight => switch (this) {
        ReviewPuzzleType.unscramble => 128,
        ReviewPuzzleType.pickEnglish => 132,
        ReviewPuzzleType.pickKurdish => 132,
        ReviewPuzzleType.trueOrFalse => 140,
      };
}
