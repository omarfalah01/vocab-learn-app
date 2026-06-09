// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VocabLearn';

  @override
  String homeGreeting(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get levelLocked => 'Locked';

  @override
  String wordsCount(int count) {
    return '$count words';
  }

  @override
  String get lessonTitle => 'Lesson';

  @override
  String get lessonComplete => 'Lesson Complete!';

  @override
  String xpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String get wordsLearned => 'Words Learned';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get continueBtn => 'Continue';

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewDone => 'Session done!';

  @override
  String get noReviewsDue => 'No reviews due!';

  @override
  String reviewedCount(int count) {
    return 'Reviewed $count words';
  }

  @override
  String get ratingAgain => 'Again';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingEasy => 'Easy';

  @override
  String get tapToFlip => 'Tap card to flip';

  @override
  String get puzzleTitle => 'Puzzle';

  @override
  String get puzzleCorrect => 'Correct!';

  @override
  String puzzleAnswer(String word) {
    return 'Answer: $word';
  }

  @override
  String get puzzleHint => 'Tap letters to build the word';

  @override
  String get nextBtn => 'Next';

  @override
  String get finishBtn => 'Finish';

  @override
  String get profileTitle => 'Profile';

  @override
  String get streak => 'Streak';

  @override
  String get xp => 'XP';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Log out';

  @override
  String get loginTitle => 'Log in';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get nameLabel => 'Name';

  @override
  String get noAccount => 'Don\'t have an account? Sign up';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Min 6 characters';

  @override
  String get enterName => 'Enter your name';

  @override
  String get gotItBtn => 'Got it';

  @override
  String get dontKnowBtn => 'Don\'t know';
}
