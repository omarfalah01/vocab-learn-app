/// One ordered step inside a level's lesson.
///
/// The backend stores a free-form JSON `data` payload per row, so this model
/// keeps `data` as a raw map and exposes a typed [ExerciseType]. Unknown types
/// parse to [ExerciseType.unknown] and are skipped by the lesson runner.
enum ExerciseType {
  watch,
  listenWord,
  listenPick,
  completeWord,
  fillBlanks,
  sentenceBlanks,
  missingLetters,
  keyboardSpelling,
  listenUnderstand,
  arrangeSentence,
  partialWord,
  tapWordsOrder,
  chatSimulation,
  unknown;

  /// Whether this step counts toward the level score. Intro/reveal steps
  /// (video and audio walkthroughs) and unknown types are not scored — only
  /// steps that require an answer (multiple choice, blanks, ordering, typing).
  bool get isScored {
    switch (this) {
      case ExerciseType.watch:
      case ExerciseType.listenWord:
      case ExerciseType.unknown:
        return false;
      default:
        return true;
    }
  }

  static ExerciseType fromKey(String key) {
    switch (key) {
      case 'watch':
        return ExerciseType.watch;
      case 'listen_word':
        return ExerciseType.listenWord;
      case 'listen_pick':
        return ExerciseType.listenPick;
      case 'complete_word':
        return ExerciseType.completeWord;
      case 'fill_blanks':
        return ExerciseType.fillBlanks;
      case 'sentence_blanks':
        return ExerciseType.sentenceBlanks;
      // arrange_lines was a duplicate of arrange_sentence (same behavior, only
      // the label differed) and was merged into it. Old rows saved with this
      // type still parse and play correctly through the same widget.
      case 'arrange_lines':
      case 'arrange_sentence':
        return ExerciseType.arrangeSentence;
      case 'missing_letters':
        return ExerciseType.missingLetters;
      case 'keyboard_spelling':
        return ExerciseType.keyboardSpelling;
      case 'listen_understand':
        return ExerciseType.listenUnderstand;
      case 'partial_word':
        return ExerciseType.partialWord;
      case 'tap_words_order':
        return ExerciseType.tapWordsOrder;
      case 'chat_simulation':
        return ExerciseType.chatSimulation;
      default:
        return ExerciseType.unknown;
    }
  }
}

class Exercise {
  final int id;
  final int levelId;
  final int? wordId;
  final String rawType;
  final ExerciseType type;
  final int sortOrder;
  final Map<String, dynamic> data;

  const Exercise({
    required this.id,
    required this.levelId,
    required this.wordId,
    required this.rawType,
    required this.type,
    required this.sortOrder,
    required this.data,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? '').toString();
    final rawData = json['data'];
    return Exercise(
      id: json['id'] as int,
      levelId: json['levelId'] as int,
      wordId: json['wordId'] as int?,
      rawType: rawType,
      type: ExerciseType.fromKey(rawType),
      sortOrder: (json['sortOrder'] ?? 0) as int,
      data: rawData is Map<String, dynamic>
          ? rawData
          : (rawData is Map ? Map<String, dynamic>.from(rawData) : <String, dynamic>{}),
    );
  }
}
