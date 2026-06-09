// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Central Kurdish (`ckb`).
class AppLocalizationsCkb extends AppLocalizations {
  AppLocalizationsCkb([String locale = 'ckb']) : super(locale);

  @override
  String get appTitle => 'فێربوونی وشە';

  @override
  String homeGreeting(String name) {
    return 'بەخێربێیتەوە، $name!';
  }

  @override
  String get levelLocked => 'قفڵکراوە';

  @override
  String wordsCount(int count) {
    return '$count وشە';
  }

  @override
  String get lessonTitle => 'وانە';

  @override
  String get lessonComplete => 'وانەکە تەواو بوو!';

  @override
  String xpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String get wordsLearned => 'وشە فێربوواو';

  @override
  String get accuracy => 'تەواوی';

  @override
  String get continueBtn => 'بەردەوامبە';

  @override
  String get reviewTitle => 'پێداچوونەوە';

  @override
  String get reviewDone => 'دانیشتنەکە تەواو بوو!';

  @override
  String get noReviewsDue => 'هیچ پێداچوونەوەیەک نییە!';

  @override
  String reviewedCount(int count) {
    return '$count وشە پێداچوونەوەی کراوە';
  }

  @override
  String get ratingAgain => 'دووبارە';

  @override
  String get ratingGood => 'باش';

  @override
  String get ratingEasy => 'ئاسان';

  @override
  String get tapToFlip => 'تووشبکە بۆ زیان کردن';

  @override
  String get puzzleTitle => 'گەمە';

  @override
  String get puzzleCorrect => 'ڕاستە!';

  @override
  String puzzleAnswer(String word) {
    return 'وەڵام: $word';
  }

  @override
  String get puzzleHint => 'تووشی نامەکان بکە بۆ دروستکردنی وشەکە';

  @override
  String get nextBtn => 'دواتر';

  @override
  String get finishBtn => 'کۆتایی';

  @override
  String get profileTitle => 'پرۆفایل';

  @override
  String get streak => 'زنجیرە';

  @override
  String get xp => 'XP';

  @override
  String get settings => 'ڕێکخستنەکان';

  @override
  String get logout => 'دەرچوون';

  @override
  String get loginTitle => 'چوونەژوورەوە';

  @override
  String get registerTitle => 'هەژمار دروست بکە';

  @override
  String get emailLabel => 'ئیمەیل';

  @override
  String get passwordLabel => 'ووشەی نهێنی';

  @override
  String get nameLabel => 'ناو';

  @override
  String get noAccount => 'هەژمارت نییە؟ تۆمارببە';

  @override
  String get invalidEmail => 'ئیمەیلێکی دروست بنووسە';

  @override
  String get passwordTooShort => 'کەمترین ٦ نامە';

  @override
  String get enterName => 'ناوت بنووسە';

  @override
  String get gotItBtn => 'فێربوومەتێ';

  @override
  String get dontKnowBtn => 'نازانم';
}
