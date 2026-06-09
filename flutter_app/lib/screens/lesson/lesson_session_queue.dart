import 'dart:math';

import '../../models/exercise.dart';

/// Runs through a level's exercises with spaced retries for wrong answers.
class LessonSessionQueue {
  LessonSessionQueue(this.exercises)
      : _queue = List.generate(exercises.length, (i) => i);

  final List<Exercise> exercises;
  final List<int> _queue;
  final Set<int> _mastered = {};
  final _random = Random();

  // First-attempt result and time per unique exercise index — used for scoring.
  final Map<int, bool> _firstCorrect = {};
  final Map<int, int> _firstTimeMs = {};

  int _position = 0;
  int _totalAttempts = 0;
  int _correctAttempts = 0;

  int get totalUnique => exercises.length;
  int get masteredCount => _mastered.length;
  int get queueLength => _queue.length;

  /// All unique exercises have been answered correctly at least once.
  bool get allMastered => _mastered.length >= totalUnique && totalUnique > 0;

  /// The learner has finished the session (after leaving the last exercise).
  bool get isFinished => _position >= _queue.length;

  /// Progress fills only when an exercise is answered correctly (mastered).
  double get progress => totalUnique == 0 ? 0 : _mastered.length / totalUnique;

  int get totalAttempts => _totalAttempts;
  int get correctAttempts => _correctAttempts;
  int get position => _position;

  Iterable<int> get _scoredIndices sync* {
    for (var i = 0; i < exercises.length; i++) {
      if (exercises[i].type.isScored) yield i;
    }
  }

  /// Number of answerable (scored) questions in this level.
  int get scoredTotal => _scoredIndices.length;

  /// Scored questions answered correctly on the first attempt.
  int get scoredCorrect =>
      _scoredIndices.where((i) => _firstCorrect[i] == true).length;

  /// Average seconds spent per scored question (first attempt only).
  /// Intro/reveal steps are excluded, so their watch time never counts.
  double get averageScoredSeconds {
    final times = [
      for (final i in _scoredIndices)
        if (_firstTimeMs[i] != null) _firstTimeMs[i]!,
    ];
    if (times.isEmpty) return 0;
    final totalMs = times.reduce((a, b) => a + b);
    return totalMs / times.length / 1000;
  }

  Exercise? get current {
    if (_queue.isEmpty || _position >= _queue.length) return null;
    return exercises[_queue[_position]];
  }

  /// Records a checked answer. Updates progress on correct without advancing.
  ///
  /// [elapsedMs] is the time the learner took on this attempt; it is only kept
  /// for the first attempt of each unique exercise, which is what scoring uses.
  void onChecked(bool correct, {int? elapsedMs}) {
    if (_position >= _queue.length) return;

    final exerciseIndex = _queue[_position];

    _totalAttempts++;
    if (correct) {
      _correctAttempts++;
      _mastered.add(exerciseIndex);
    }

    if (!_firstCorrect.containsKey(exerciseIndex)) {
      _firstCorrect[exerciseIndex] = correct;
      if (elapsedMs != null) _firstTimeMs[exerciseIndex] = elapsedMs;
    }
  }

  /// Advances to the next exercise. Wrong answers are re-queued 2–3 steps later.
  void onLeave(bool correct) {
    if (_position >= _queue.length) return;

    if (allMastered) {
      // Keep showing the last exercise until the learner leaves it, then finish.
      _position = _queue.length;
      return;
    }

    if (!correct) {
      final exerciseIndex = _queue[_position];
      final delay = 2 + _random.nextInt(2);
      final insertAt = (_position + 1 + delay).clamp(0, _queue.length);
      _queue.insert(insertAt, exerciseIndex);
    }

    _position++;
  }

  /// Single-step submit for exercises without a separate check phase (e.g. watch).
  void submit(bool correct) {
    onChecked(correct);
    onLeave(correct);
  }
}
