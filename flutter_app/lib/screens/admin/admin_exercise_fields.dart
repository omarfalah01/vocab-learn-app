import 'dart:convert';

import 'admin_chat_steps_editor.dart';

const defaultVideoUrl = 'http://192.168.1.139:3000/media/hello.mp4';
const defaultAudioUrl = 'http://192.168.1.139:3000/media/hello.mp3';

const exerciseTypes = [
  'watch',
  'listen_word',
  'listen_pick',
  'listen_understand',
  'complete_word',
  'fill_blanks',
  'sentence_blanks',
  'arrange_lines',
  'missing_letters',
  'keyboard_spelling',
  'arrange_sentence',
  'partial_word',
  'tap_words_order',
  'chat_simulation',
];

/// Human-readable labels for the admin exercise type dropdown.
const exerciseTypeLabels = <String, String>{
  'watch': 'Watch (video + word)',
  'listen_word': 'Listen word (audio + word)',
  'listen_pick': 'Listen & pick (video quiz)',
  'listen_understand': 'Listen & understand (video quiz)',
  'complete_word': 'Complete the word',
  'fill_blanks': 'Fill in the blanks',
  'sentence_blanks': 'Sentence blanks',
  'arrange_lines': 'Arrange parts in order',
  'missing_letters': 'Missing letters',
  'keyboard_spelling': 'Spell the word (keyboard)',
  'arrange_sentence': 'Arrange sentence',
  'partial_word': 'Partial word (guess)',
  'tap_words_order': 'Tap words in order',
  'chat_simulation': 'Chat simulation',
};

String exerciseTypeLabel(String type) => exerciseTypeLabels[type] ?? type;

class ExerciseFieldDef {
  final String key;
  final String label;
  final String hint;
  final int maxLines;

  const ExerciseFieldDef({
    required this.key,
    required this.label,
    this.hint = '',
    this.maxLines = 1,
  });
}

const exerciseFieldsByType = <String, List<ExerciseFieldDef>>{
  'watch': [
    ExerciseFieldDef(key: 'word', label: 'Word shown', hint: 'hello'),
    ExerciseFieldDef(key: 'translation', label: 'Translation', hint: 'سڵاو'),
    ExerciseFieldDef(
      key: 'clips',
      label: 'Video URLs (one per line)',
      hint: defaultVideoUrl,
      maxLines: 3,
    ),
  ],
  'listen_word': [
    ExerciseFieldDef(key: 'word', label: 'Word shown', hint: 'hello'),
    ExerciseFieldDef(key: 'translation', label: 'Translation', hint: 'سڵاو'),
    ExerciseFieldDef(
      key: 'clips',
      label: 'Audio URLs (one per line)',
      hint: defaultAudioUrl,
      maxLines: 3,
    ),
  ],
  'listen_pick': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'prompt', label: 'Question', hint: 'What does this mean?'),
    ExerciseFieldDef(key: 'options', label: 'Options (comma separated)', hint: 'سڵاو, ئاو, کتێب'),
    ExerciseFieldDef(key: 'answer', label: 'Correct option index (0 = first)', hint: '0'),
  ],
  'listen_understand': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'prompt', label: 'Question', hint: 'What do you hear?'),
    ExerciseFieldDef(key: 'options', label: 'Options (comma separated)', hint: 'سڵاو, ئاو, کتێب'),
    ExerciseFieldDef(key: 'answer', label: 'Correct option index (0 = first)', hint: '0'),
  ],
  'complete_word': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'word', label: 'Full word', hint: 'water'),
    ExerciseFieldDef(key: 'given', label: 'Visible part (start or end of word)', hint: 'wa or ter'),
    ExerciseFieldDef(key: 'choices', label: 'Choices (comma separated)', hint: 'ter, der, len'),
    ExerciseFieldDef(key: 'answer', label: 'Correct choice index', hint: '0'),
  ],
  'fill_blanks': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'answer', label: 'Blank answers in order (comma)', hint: 'good, morning'),
    ExerciseFieldDef(key: 'choices', label: 'All choices (comma)', hint: 'good, morning, night, bad'),
  ],
  'sentence_blanks': [
    ExerciseFieldDef(key: 'nativePrompt', label: 'Native sentence', hint: 'من دڵخۆشم'),
    ExerciseFieldDef(
      key: 'pattern',
      label: 'Target pattern (comma, use _ for blank)',
      hint: 'I, _, happy',
    ),
    ExerciseFieldDef(key: 'answer', label: 'Blank answers in order (comma)', hint: 'am'),
    ExerciseFieldDef(key: 'choices', label: 'Choices (comma)', hint: 'am, is, are'),
  ],
  'arrange_lines': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'parts', label: 'Parts in correct order (comma)', hint: 'Good, morning, friend'),
  ],
  'missing_letters': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'word', label: 'Full word', hint: 'friend'),
    ExerciseFieldDef(key: 'missing', label: 'Missing letter indexes (comma, 0-based)', hint: '1, 4'),
    ExerciseFieldDef(key: 'choices', label: 'Letter choices (comma)', hint: 'r, n, a, o'),
  ],
  'keyboard_spelling': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'word', label: 'Word to spell', hint: 'book'),
  ],
  'arrange_sentence': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(
      key: 'words',
      label: 'Words in correct order (comma)',
      hint: 'I, drink, water, every, day',
    ),
  ],
  'partial_word': [
    ExerciseFieldDef(key: 'videoUrl', label: 'Video URL', hint: defaultVideoUrl),
    ExerciseFieldDef(key: 'word', label: 'Full word', hint: 'house'),
    ExerciseFieldDef(key: 'hiddenFrom', label: 'Hide letters from index', hint: '3'),
    ExerciseFieldDef(key: 'options', label: 'Options (comma)', hint: 'house, horse, mouse'),
    ExerciseFieldDef(key: 'answer', label: 'Correct option index', hint: '0'),
  ],
  'tap_words_order': [
    ExerciseFieldDef(key: 'nativePrompt', label: 'Native sentence (optional)', hint: 'ڕۆژێکی باش'),
    ExerciseFieldDef(key: 'words', label: 'Words in correct order (comma)', hint: 'Have, a, nice, day'),
  ],
  'chat_simulation': [],
};

Map<String, String> defaultFieldValues(String type) {
  final values = <String, String>{};
  for (final field in exerciseFieldsByType[type] ?? const []) {
    values[field.key] = '';
  }
  if (type == 'chat_simulation') {
    values['steps'] = defaultChatStepsJson();
  }
  return values;
}

/// Converts stored exercise JSON back into admin form field strings.
Map<String, String> exerciseDataToFieldValues(String type, Map<String, dynamic> data) {
  String s(dynamic v) => v?.toString() ?? '';
  List<String> csv(dynamic v) {
    if (v is List) return v.map((e) => e?.toString() ?? '').toList();
    return const [];
  }

  switch (type) {
    case 'watch':
      final clips = data['clips'];
      return {
        'word': s(data['word']),
        'translation': s(data['translation']),
        'clips': clips is List ? clips.join('\n') : s(data['videoUrl']),
      };
    case 'listen_word':
      final audioClips = data['clips'];
      return {
        'word': s(data['word']),
        'translation': s(data['translation']),
        'clips': audioClips is List ? audioClips.join('\n') : s(data['audioUrl']),
      };
    case 'listen_pick':
    case 'listen_understand':
      return {
        'videoUrl': s(data['videoUrl']),
        'prompt': s(data['prompt']),
        'options': csv(data['options']).join(', '),
        'answer': s(data['answer']),
      };
    case 'complete_word':
      return {
        'videoUrl': s(data['videoUrl']),
        'word': s(data['word']),
        'given': s(data['given']),
        'choices': csv(data['choices']).join(', '),
        'answer': s(data['answer']),
      };
    case 'fill_blanks':
      return {
        'videoUrl': s(data['videoUrl']),
        'answer': csv(data['answer']).join(', '),
        'choices': csv(data['choices']).join(', '),
      };
    case 'sentence_blanks':
      final pattern = data['pattern'];
      return {
        'nativePrompt': s(data['nativePrompt']),
        'pattern': pattern is List
            ? pattern.map((p) => p == null ? '_' : p.toString()).join(', ')
            : '',
        'answer': csv(data['answer']).join(', '),
        'choices': csv(data['choices']).join(', '),
      };
    case 'arrange_lines':
      return {
        'videoUrl': s(data['videoUrl']),
        'parts': csv(data['parts']).join(', '),
      };
    case 'missing_letters':
      return {
        'videoUrl': s(data['videoUrl']),
        'word': s(data['word']),
        'missing': csv(data['missing']).join(', '),
        'choices': csv(data['choices']).join(', '),
      };
    case 'keyboard_spelling':
      return {
        'videoUrl': s(data['videoUrl']),
        'word': s(data['word']),
      };
    case 'arrange_sentence':
      return {
        'videoUrl': s(data['videoUrl']),
        'words': csv(data['words']).join(', '),
      };
    case 'tap_words_order':
      return {
        'nativePrompt': s(data['nativePrompt']),
        'words': csv(data['words']).join(', '),
      };
    case 'partial_word':
      return {
        'videoUrl': s(data['videoUrl']),
        'word': s(data['word']),
        'hiddenFrom': s(data['hiddenFrom']),
        'options': csv(data['options']).join(', '),
        'answer': s(data['answer']),
      };
    case 'chat_simulation':
      return {
        'steps': const JsonEncoder.withIndent('  ').convert(data['steps'] ?? []),
      };
    default:
      return {};
  }
}

List<String> _splitCsv(String raw) =>
    raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

List<String> _splitLines(String raw) =>
    raw.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

int _int(String raw, {int fallback = 0}) => int.tryParse(raw.trim()) ?? fallback;

Map<String, dynamic> buildExerciseData(String type, Map<String, String> values) {
  String v(String key) => values[key]?.trim() ?? '';

  switch (type) {
    case 'watch':
      return {
        'word': v('word'),
        'translation': v('translation'),
        'clips': _splitLines(v('clips')),
      };
    case 'listen_word':
      return {
        'word': v('word'),
        'translation': v('translation'),
        'clips': _splitLines(v('clips')),
      };
    case 'listen_pick':
    case 'listen_understand':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        if (v('prompt').isNotEmpty) 'prompt': v('prompt'),
        'options': _splitCsv(v('options')),
        'answer': _int(v('answer')),
      };
    case 'complete_word':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'word': v('word'),
        'given': v('given'),
        'choices': _splitCsv(v('choices')),
        'answer': _int(v('answer')),
      };
    case 'fill_blanks':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'answer': _splitCsv(v('answer')),
        'choices': _splitCsv(v('choices')),
      };
    case 'sentence_blanks':
      return {
        if (v('nativePrompt').isNotEmpty) 'nativePrompt': v('nativePrompt'),
        'pattern': _splitCsv(v('pattern')).map((p) => p == '_' ? null : p).toList(),
        'answer': _splitCsv(v('answer')),
        'choices': _splitCsv(v('choices')),
      };
    case 'arrange_lines':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'parts': _splitCsv(v('parts')),
      };
    case 'missing_letters':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'word': v('word'),
        'missing': _splitCsv(v('missing')).map(_int).toList(),
        'choices': _splitCsv(v('choices')),
      };
    case 'keyboard_spelling':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'word': v('word'),
      };
    case 'arrange_sentence':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'words': _splitCsv(v('words')),
      };
    case 'tap_words_order':
      return {
        if (v('nativePrompt').isNotEmpty) 'nativePrompt': v('nativePrompt'),
        'words': _splitCsv(v('words')),
      };
    case 'partial_word':
      return {
        if (v('videoUrl').isNotEmpty) 'videoUrl': v('videoUrl'),
        'word': v('word'),
        'hiddenFrom': _int(v('hiddenFrom')),
        'options': _splitCsv(v('options')),
        'answer': _int(v('answer')),
      };
    case 'chat_simulation':
      final stepsRaw = v('steps');
      if (stepsRaw.isEmpty) return {'steps': <Map<String, dynamic>>[]};
      final parsed = jsonDecode(stepsRaw);
      return {'steps': parsed is List ? parsed : <Map<String, dynamic>>[]};
    default:
      return {};
  }
}

String? validateExerciseData(String type, Map<String, dynamic> data) {
  if (data.isEmpty) return 'Could not build exercise data';

  switch (type) {
    case 'watch':
      if ((data['clips'] as List?)?.isEmpty ?? true) return 'Add at least one video URL';
      return null;
    case 'listen_word':
      if ((data['clips'] as List?)?.isEmpty ?? true) return 'Add at least one audio URL';
      return null;
    case 'listen_pick':
    case 'listen_understand':
    case 'partial_word':
      final options = data['options'] as List?;
      if (options == null || options.length < 2) return 'Need at least 2 options';
      return null;
    case 'complete_word':
      final word = data['word']?.toString() ?? '';
      final given = data['given']?.toString() ?? '';
      if (given.isEmpty) return 'Add the visible part of the word';
      final w = word.toLowerCase();
      final g = given.toLowerCase();
      if (word.isNotEmpty && !w.startsWith(g) && !w.endsWith(g)) {
        return 'Visible part must match the start or end of the full word';
      }
      final choices = data['choices'] as List?;
      if (choices == null || choices.length < 2) return 'Need at least 2 choices';
      return null;
    case 'fill_blanks':
      final answer = data['answer'] as List?;
      final choices = data['choices'] as List?;
      if (answer == null || answer.isEmpty) return 'Add blank answers';
      if (choices == null || choices.length < answer.length) return 'Need enough choices';
      return null;
    case 'chat_simulation':
      final steps = data['steps'];
      if (steps is! List || steps.isEmpty) {
        return 'Add at least one chat step';
      }
      for (var i = 0; i < steps.length; i++) {
        final step = steps[i];
        if (step is! Map) return 'Step ${i + 1} is invalid';
        final message = step['message']?.toString().trim() ?? '';
        if (message.isEmpty) return 'Step ${i + 1}: add their message';
        final options = step['options'];
        if (options is! List || options.length < 2) {
          return 'Step ${i + 1}: add at least 2 reply options';
        }
        final answer = step['answer'];
        if (answer is! int || answer < 0 || answer >= options.length) {
          return 'Step ${i + 1}: pick a valid correct reply';
        }
      }
      return null;
    default:
      return null;
  }
}
