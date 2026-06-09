import 'dart:math';

import 'package:flutter/material.dart';

import '../../../models/exercise.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/kurdish_text.dart';
import 'exercise_kit.dart';

/// Builds the widget for one [Exercise]. Returns null when the type is unknown
/// or the payload is missing required fields, so the runner can skip it without
/// ever throwing.
Widget? buildExerciseView(
  Exercise ex, {
  required ExerciseDone onDone,
  ExerciseChecked? onChecked,
}) {
  final d = ex.data;
  switch (ex.type) {
    case ExerciseType.watch:
      var clips = asStringList(d['clips']).where((c) => c.isNotEmpty).toList();
      final single = asString(d['videoUrl']);
      if (clips.isEmpty && single != null) clips = [single];
      if (clips.isEmpty && asString(d['word']) == null) return null;
      return WatchExercise(
        clips: clips,
        word: asString(d['word']) ?? '',
        translation: asString(d['translation']) ?? '',
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.listenWord:
      var audioClips = asStringList(d['clips']).where((c) => c.isNotEmpty).toList();
      final audioUrl = asString(d['audioUrl']);
      if (audioClips.isEmpty && audioUrl != null) audioClips = [audioUrl];
      if (audioClips.isEmpty && asString(d['word']) == null) return null;
      return ListenWordExercise(
        clips: audioClips,
        word: asString(d['word']) ?? '',
        translation: asString(d['translation']) ?? '',
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.listenPick:
    case ExerciseType.listenUnderstand:
      final options = asStringList(d['options']);
      if (options.length < 2) return null;
      return ChoiceExercise(
        videoUrl: asString(d['videoUrl']),
        prompt: asString(d['prompt']) ??
            (ex.type == ExerciseType.listenUnderstand ? 'What do you hear?' : 'What does this mean?'),
        options: options,
        answer: asInt(d['answer']).clamp(0, options.length - 1),
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.completeWord:
      final choices = asStringList(d['choices']);
      final word = asString(d['word']);
      final given = asString(d['given']) ?? '';
      if (choices.length < 2 || word == null || given.isEmpty) return null;
      final wordLower = word.toLowerCase();
      final givenLower = given.toLowerCase();
      if (!wordLower.startsWith(givenLower) && !wordLower.endsWith(givenLower)) return null;
      final answerIndex = asInt(d['answer']).clamp(0, choices.length - 1);
      final isSuffix = !wordLower.startsWith(givenLower) && wordLower.endsWith(givenLower);
      final headerExtra = isSuffix
          ? _WordFragment(beforeBlank: '', afterBlank: given)
          : _WordFragment(beforeBlank: given, afterBlank: '');
      final missing = choices[answerIndex];
      final correctReveal = isSuffix ? '$missing$given' : '$given$missing';
      return ChoiceExercise(
        videoUrl: asString(d['videoUrl']),
        prompt: 'Complete the word',
        headerExtra: headerExtra,
        correctReveal: correctReveal,
        options: choices,
        answer: answerIndex,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.partialWord:
      final options = asStringList(d['options']);
      final word = asString(d['word']);
      if (options.length < 2 || word == null) return null;
      final hiddenFrom = asInt(d['hiddenFrom'], fallback: (word.length / 2).ceil())
          .clamp(0, word.length);
      final masked = word.substring(0, hiddenFrom) + '•' * (word.length - hiddenFrom);
      return ChoiceExercise(
        videoUrl: asString(d['videoUrl']),
        prompt: 'Which word is it?',
        headerExtra: _WordFragment(beforeBlank: masked, blank: ''),
        correctReveal: word,
        options: options,
        answer: asInt(d['answer']).clamp(0, options.length - 1),
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.fillBlanks:
      final answer = asStringList(d['answer']);
      final choices = asStringList(d['choices']);
      if (answer.isEmpty || choices.length < answer.length) return null;
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        nativePrompt: asString(d['nativePrompt']),
        slots: List.generate(answer.length, (_) => Slot.blank()),
        answer: answer,
        pool: choices,
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.sentenceBlanks:
      final answer = asStringList(d['answer']);
      final choices = asStringList(d['choices']);
      final pattern = d['pattern'];
      if (pattern is! List || answer.isEmpty || choices.length < answer.length) return null;
      final slots = pattern
          .map((p) => p == null ? Slot.blank() : Slot.fixed(p.toString()))
          .toList();
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        nativePrompt: asString(d['nativePrompt']),
        slots: slots,
        answer: answer,
        pool: choices,
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.arrangeLines:
      final parts = asStringList(d['parts']);
      if (parts.length < 2) return null;
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        nativePrompt: asString(d['nativePrompt']),
        prompt: 'Arrange the parts in order',
        slots: List.generate(parts.length, (_) => Slot.blank()),
        answer: parts,
        pool: List.of(parts),
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.arrangeSentence:
      final words = asStringList(d['words']);
      if (words.length < 2) return null;
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        nativePrompt: asString(d['nativePrompt']),
        prompt: 'Put the words in order',
        slots: List.generate(words.length, (_) => Slot.blank()),
        answer: words,
        pool: List.of(words),
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.tapWordsOrder:
      final words = asStringList(d['words']);
      if (words.length < 2) return null;
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        nativePrompt: asString(d['nativePrompt']),
        prompt: 'Tap the words in order',
        slots: List.generate(words.length, (_) => Slot.blank()),
        answer: words,
        pool: List.of(words),
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.missingLetters:
      final word = asString(d['word']);
      final choices = asStringList(d['choices']);
      final missingRaw = d['missing'];
      if (word == null || choices.length < 2 || missingRaw is! List) return null;
      final missing = missingRaw.map((e) => asInt(e)).where((i) => i >= 0 && i < word.length).toSet();
      if (missing.isEmpty) return null;
      final slots = <Slot>[];
      final answer = <String>[];
      for (var i = 0; i < word.length; i++) {
        if (missing.contains(i)) {
          slots.add(Slot.blank());
          answer.add(word[i]);
        } else {
          slots.add(Slot.fixed(word[i]));
        }
      }
      return BlanksExercise(
        videoUrl: asString(d['videoUrl']),
        prompt: 'Fill in the missing letters',
        slots: slots,
        answer: answer,
        pool: choices,
        style: BlankStyle.box,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.keyboardSpelling:
      final word = asString(d['word']);
      if (word == null) return null;
      return KeyboardSpellingExercise(
        videoUrl: asString(d['videoUrl']),
        word: word,
        onChecked: onChecked,
        onDone: onDone,
      );

    case ExerciseType.chatSimulation:
      final stepsRaw = d['steps'];
      if (stepsRaw is! List || stepsRaw.isEmpty) return null;
      final steps = <ChatStep>[];
      for (final s in stepsRaw) {
        if (s is! Map) continue;
        final options = asStringList(s['options']);
        final message = asString(s['message']);
        if (message == null || options.length < 2) continue;
        steps.add(ChatStep(
          message: message,
          options: options,
          answer: asInt(s['answer']).clamp(0, options.length - 1),
        ));
      }
      if (steps.isEmpty) return null;
      return ChatSimulationExercise(steps: steps, onChecked: onChecked, onDone: onDone);

    case ExerciseType.unknown:
      return null;
  }
}

// ── Watch ─────────────────────────────────────────────────────────────────────

class WatchExercise extends StatefulWidget {
  final List<String> clips;
  final String word;
  final String translation;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const WatchExercise({
    super.key,
    required this.clips,
    required this.word,
    required this.translation,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<WatchExercise> createState() => _WatchExerciseState();
}

class _WatchExerciseState extends State<WatchExercise> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clips = widget.clips;
    final colors = context.appColors;
    return ExerciseShell(
      primaryLabel: 'Continue',
      primaryEnabled: true,
      onPrimary: () {
        widget.onChecked?.call(true);
        widget.onDone(true);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (clips.isNotEmpty) ...[
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _controller,
                itemCount: clips.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ExerciseVideo(url: clips[i]),
                ),
              ),
            ),
            if (clips.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(clips.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : colors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
            const SizedBox(height: 24),
          ],
          if (widget.word.isNotEmpty)
            Text(
              widget.word,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          if (widget.translation.isNotEmpty) ...[
            const SizedBox(height: 8),
            KurdishText(
              kurdishText: widget.translation,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Listen (audio + word, like watch but with sound) ───────────────────────────

class ListenWordExercise extends StatefulWidget {
  final List<String> clips;
  final String word;
  final String translation;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const ListenWordExercise({
    super.key,
    required this.clips,
    required this.word,
    required this.translation,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<ListenWordExercise> createState() => _ListenWordExerciseState();
}

class _ListenWordExerciseState extends State<ListenWordExercise> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clips = widget.clips;
    final colors = context.appColors;
    return ExerciseShell(
      primaryLabel: 'Continue',
      primaryEnabled: true,
      onPrimary: () {
        widget.onChecked?.call(true);
        widget.onDone(true);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (clips.isNotEmpty) ...[
            SizedBox(
              height: 140,
              child: PageView.builder(
                controller: _controller,
                itemCount: clips.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ExerciseAudio(url: clips[i]),
                ),
              ),
            ),
            if (clips.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(clips.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : colors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
            const SizedBox(height: 24),
          ],
          if (widget.word.isNotEmpty)
            Text(
              widget.word,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          if (widget.translation.isNotEmpty) ...[
            const SizedBox(height: 8),
            KurdishText(
              kurdishText: widget.translation,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Single-choice (listen / understand / complete / partial) ───────────────────

class ChoiceExercise extends StatefulWidget {
  final String? videoUrl;
  final String prompt;
  final Widget? headerExtra;
  final String? correctReveal;
  final List<String> options;
  final int answer;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const ChoiceExercise({
    super.key,
    this.videoUrl,
    required this.prompt,
    this.headerExtra,
    this.correctReveal,
    required this.options,
    required this.answer,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<ChoiceExercise> createState() => _ChoiceExerciseState();
}

class _ChoiceExerciseState extends State<ChoiceExercise> {
  int? _selected;
  bool _checked = false;
  late final List<String> _displayOptions;
  late final int _correctIndex;

  @override
  void initState() {
    super.initState();
    final order = List.generate(widget.options.length, (i) => i)..shuffle(Random());
    _displayOptions = order.map((i) => widget.options[i]).toList();
    _correctIndex = order.indexOf(widget.answer);
  }

  @override
  Widget build(BuildContext context) {
    final correct = _selected == _correctIndex;

    return ExerciseShell(
      primaryLabel: _checked ? 'Continue' : 'Check',
      primaryEnabled: _selected != null,
      feedback: _checked ? (correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong) : null,
      onPrimary: () {
        if (_checked) {
          widget.onDone(correct);
        } else {
          setState(() => _checked = true);
          widget.onChecked?.call(correct);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.videoUrl != null) ...[
            ExerciseVideo(url: widget.videoUrl),
            const SizedBox(height: 20),
          ],
          ExercisePrompt(widget.prompt),
          if (_checked && correct && widget.correctReveal != null) ...[
            CorrectRevealText(widget.correctReveal!),
            const SizedBox(height: 16),
          ] else if (widget.headerExtra != null) ...[
            widget.headerExtra!,
            const SizedBox(height: 16),
          ],
          for (var i = 0; i < _displayOptions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ChoicePill(
                label: _displayOptions[i],
                selected: _selected == i && !_checked,
                feedback: _checked ? _choiceFeedback(i, correct) : null,
                onTap: _checked ? null : () => setState(() => _selected = i),
              ),
            ),
        ],
      ),
    );
  }

  ExerciseFeedback? _choiceFeedback(int index, bool correct) {
    if (correct) {
      return index == _selected ? ExerciseFeedback.correct : null;
    }
    if (index == _correctIndex) return ExerciseFeedback.correct;
    if (index == _selected) return ExerciseFeedback.wrong;
    return null;
  }
}

class _WordFragment extends StatelessWidget {
  final String beforeBlank;
  final String afterBlank;
  final String blank;

  const _WordFragment({
    this.beforeBlank = '',
    this.afterBlank = '',
    this.blank = '__',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$beforeBlank$blank$afterBlank',
        style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
      ),
    );
  }
}

// ── Tap-to-fill blanks (fill / sentence / arrange / missing letters) ───────────

enum BlankStyle { box, line }

class Slot {
  final String? fixed;
  const Slot._(this.fixed);
  factory Slot.fixed(String text) => Slot._(text);
  factory Slot.blank() => const Slot._(null);
  bool get isBlank => fixed == null;
}

class BlanksExercise extends StatefulWidget {
  final String? videoUrl;
  final String? nativePrompt;
  final String? prompt;
  final List<Slot> slots;
  final List<String> answer; // expected tokens for the blanks, in order
  final List<String> pool; // selectable tokens (shuffled on screen)
  final BlankStyle style;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const BlanksExercise({
    super.key,
    this.videoUrl,
    this.nativePrompt,
    this.prompt,
    required this.slots,
    required this.answer,
    required this.pool,
    required this.style,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<BlanksExercise> createState() => _BlanksExerciseState();
}

class _BlanksExerciseState extends State<BlanksExercise> {
  late final List<String> _pool;
  late final List<int> _blankSlotIndexes; // slot indexes that are blanks, in order
  late final List<int?> _fills; // pool index placed in each blank
  final Set<int> _used = {};
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _pool = List.of(widget.pool)..shuffle(Random());
    _blankSlotIndexes = [
      for (var i = 0; i < widget.slots.length; i++)
        if (widget.slots[i].isBlank) i,
    ];
    _fills = List<int?>.filled(widget.answer.length, null);
  }

  void _place(int poolIndex) {
    if (_checked || _used.contains(poolIndex)) return;
    final next = _fills.indexWhere((e) => e == null);
    if (next == -1) return;
    setState(() {
      _fills[next] = poolIndex;
      _used.add(poolIndex);
    });
  }

  void _clear(int blankOrder) {
    if (_checked) return;
    final poolIndex = _fills[blankOrder];
    if (poolIndex == null) return;
    setState(() {
      _fills[blankOrder] = null;
      _used.remove(poolIndex);
    });
  }

  bool get _allFilled => !_fills.contains(null);

  bool get _correct {
    for (var i = 0; i < widget.answer.length; i++) {
      final pi = _fills[i];
      if (pi == null) return false;
      if (_pool[pi].toLowerCase() != widget.answer[i].toLowerCase()) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ExerciseShell(
      primaryLabel: _checked ? 'Continue' : 'Check',
      primaryEnabled: _allFilled,
      feedback: _checked ? (_correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong) : null,
      onPrimary: () {
        if (_checked) {
          widget.onDone(_correct);
        } else {
          setState(() => _checked = true);
          widget.onChecked?.call(_correct);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.videoUrl != null) ...[
            ExerciseVideo(url: widget.videoUrl),
            const SizedBox(height: 20),
          ],
          if (widget.nativePrompt != null) ...[
            KurdishText(
              kurdishText: widget.nativePrompt!,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
          ],
          if (widget.prompt != null) ExercisePrompt(widget.prompt!),
          _buildSlots(context),
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _pool.length; i++)
                ChoicePill(
                  label: _pool[i],
                  used: _used.contains(i) && !_checked,
                  feedback: _checked && _used.contains(i)
                      ? (_correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong)
                      : null,
                  onTap: () => _place(i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlots(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < widget.slots.length; i++) _slotWidget(context, i),
      ],
    );
  }

  Widget _slotWidget(BuildContext context, int slotIndex) {
    final colors = context.appColors;
    final slot = widget.slots[slotIndex];
    if (!slot.isBlank) {
      return Text(
        slot.fixed!,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      );
    }

    final blankOrder = _blankSlotIndexes.indexOf(slotIndex);
    final poolIndex = _fills[blankOrder];
    final token = poolIndex == null ? null : _pool[poolIndex];

    ExerciseFeedback? fb;
    if (_checked) {
      if (_correct) {
        fb = ExerciseFeedback.correct;
      } else if (token != null) {
        fb = token.toLowerCase() == widget.answer[blankOrder].toLowerCase()
            ? ExerciseFeedback.correct
            : ExerciseFeedback.wrong;
      }
    }

    Color border = colors.border;
    Color bg = token == null ? colors.surfaceVariant.withValues(alpha: 0.5) : colors.surface;
    Color fg = colors.textPrimary;
    if (fb == ExerciseFeedback.correct) {
      border = AppColors.easyText;
      bg = AppColors.easy.withValues(alpha: 0.35);
      fg = AppColors.easyText;
    } else if (fb == ExerciseFeedback.wrong) {
      border = AppColors.againText;
      bg = AppColors.again.withValues(alpha: 0.35);
      fg = AppColors.againText;
    } else if (token != null) {
      final brightness = Theme.of(context).brightness;
      border = AppColors.primary;
      bg = colors.selectedFill(brightness);
      fg = colors.selectedText(brightness);
    }

    return GestureDetector(
      onTap: token == null || _checked ? null : () => _clear(blankOrder),
      child: Container(
        constraints: const BoxConstraints(minWidth: 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: border, width: token != null && fb == null ? 2 : 1.5),
        ),
        child: Text(
          token ?? ' ',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: token == null ? colors.textHint : fg,
          ),
        ),
      ),
    );
  }
}

// ── Keyboard spelling ──────────────────────────────────────────────────────────

class KeyboardSpellingExercise extends StatefulWidget {
  final String? videoUrl;
  final String word;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const KeyboardSpellingExercise({
    super.key,
    this.videoUrl,
    required this.word,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<KeyboardSpellingExercise> createState() => _KeyboardSpellingExerciseState();
}

class _KeyboardSpellingExerciseState extends State<KeyboardSpellingExercise> {
  final List<String> _typed = [];
  late final Map<String, int> _neededLetterCounts;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _neededLetterCounts = {};
    for (final ch in widget.word.toLowerCase().split('')) {
      _neededLetterCounts[ch] = (_neededLetterCounts[ch] ?? 0) + 1;
    }
  }

  bool get _full => _typed.length >= widget.word.length;
  bool get _correct => _typed.join().toLowerCase() == widget.word.toLowerCase();

  Map<String, int> get _usedLetterCounts {
    final counts = <String, int>{};
    for (final ch in _typed) {
      final lower = ch.toLowerCase();
      counts[lower] = (counts[lower] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> get _highlightRemaining {
    final remaining = <String, int>{};
    for (final entry in _neededLetterCounts.entries) {
      final left = entry.value - (_usedLetterCounts[entry.key] ?? 0);
      if (left > 0) remaining[entry.key] = left;
    }
    return remaining;
  }

  void _typeLetter(String letter) {
    if (_checked || _full) return;
    if ((_highlightRemaining[letter] ?? 0) <= 0) return;
    setState(() => _typed.add(letter));
  }

  void _deleteLast() {
    if (_checked || _typed.isEmpty) return;
    setState(() => _typed.removeLast());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ExerciseShell(
      primaryLabel: _checked ? 'Continue' : 'Check',
      primaryEnabled: _full,
      feedback: _checked ? (_correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong) : null,
      pinnedBottom: ExerciseSpellingKeyboard(
        highlightRemaining: _highlightRemaining,
        enabled: !_checked,
        onLetter: _typeLetter,
        onBackspace: _deleteLast,
      ),
      onPrimary: () {
        if (_checked) {
          widget.onDone(_correct);
        } else {
          setState(() => _checked = true);
          widget.onChecked?.call(_correct);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.videoUrl != null) ...[
            ExerciseVideo(url: widget.videoUrl),
            const SizedBox(height: 20),
          ],
          const ExercisePrompt('Spell the word'),
          const SizedBox(height: 8),
          Center(
            child: Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(widget.word.length, (i) {
                final ch = i < _typed.length ? _typed[i] : '';
                final expected = widget.word[i].toLowerCase();
                final matches = ch.isNotEmpty && ch.toLowerCase() == expected;

                Color border = colors.border;
                Color fill = colors.surfaceVariant.withValues(alpha: 0.45);
                Color textColor = colors.textPrimary;

                if (_checked) {
                  if (_correct) {
                    border = AppColors.easyText;
                    fill = AppColors.easy.withValues(alpha: 0.35);
                    textColor = AppColors.easyText;
                  } else {
                    border = matches ? AppColors.easyText : AppColors.againText;
                    fill = matches
                        ? AppColors.easy.withValues(alpha: 0.35)
                        : AppColors.again.withValues(alpha: 0.35);
                    textColor = matches ? AppColors.easyText : AppColors.againText;
                  }
                } else if (ch.isNotEmpty) {
                  final brightness = Theme.of(context).brightness;
                  border = AppColors.primary;
                  fill = colors.selectedFill(brightness);
                  textColor = colors.selectedText(brightness);
                }

                return Container(
                  width: 40,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: border, width: 2),
                  ),
                  child: Text(
                    ch,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ch.isEmpty ? colors.textHint : textColor,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Chat simulation ────────────────────────────────────────────────────────────

class ChatStep {
  final String message;
  final List<String> options;
  final int answer;
  const ChatStep({required this.message, required this.options, required this.answer});
}

class _ChatBubble {
  final String text;
  final bool fromUser;
  const _ChatBubble(this.text, {required this.fromUser});
}

class ChatSimulationExercise extends StatefulWidget {
  final List<ChatStep> steps;
  final ExerciseChecked? onChecked;
  final ExerciseDone onDone;

  const ChatSimulationExercise({
    super.key,
    required this.steps,
    this.onChecked,
    required this.onDone,
  });

  @override
  State<ChatSimulationExercise> createState() => _ChatSimulationExerciseState();
}

class _ChatSimulationExerciseState extends State<ChatSimulationExercise> {
  final List<_ChatBubble> _history = [];
  final ScrollController _scrollController = ScrollController();
  final _random = Random();
  int _step = 0;
  int? _wrong;
  bool _busy = false;
  bool _showTyping = false;
  bool _awaitingContinue = false;
  List<String> _displayOptions = [];
  int _correctDisplayIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _receiveMessage(widget.steps[0].message, 0);
    });
  }

  void _prepareOptionsForStep(int stepIndex) {
    final step = widget.steps[stepIndex];
    final order = List.generate(step.options.length, (i) => i)..shuffle(_random);
    _displayOptions = order.map((i) => step.options[i]).toList();
    _correctDisplayIndex = order.indexOf(step.answer);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _receiveMessage(String text, int stepIndex) async {
    setState(() => _showTyping = true);
    _scrollToBottom();
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() {
      _showTyping = false;
      _history.add(_ChatBubble(text, fromUser: false));
      _prepareOptionsForStep(stepIndex);
    });
    _scrollToBottom();
  }

  Future<void> _pick(int displayIndex) async {
    if (_busy || _showTyping) return;

    if (displayIndex != _correctDisplayIndex) {
      setState(() => _wrong = displayIndex);
      return;
    }

    setState(() {
      _wrong = null;
      _busy = true;
    });

    // Brief pause like the message is being sent.
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _history.add(_ChatBubble(_displayOptions[displayIndex], fromUser: true)));
    _scrollToBottom();

    final next = _step + 1;
    if (next >= widget.steps.length) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _step = next;
        _busy = false;
        _awaitingContinue = true;
      });
      widget.onChecked?.call(true);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() => _busy = false);
    await _receiveMessage(widget.steps[next].message, next);
    if (!mounted) return;
    setState(() => _step = next);
  }

  @override
  Widget build(BuildContext context) {
    final done = _step >= widget.steps.length;
    final canReply = !done && !_busy && !_showTyping;
    final options = canReply ? _displayOptions : const <String>[];

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            itemCount: _history.length + (_showTyping ? 1 : 0),
            itemBuilder: (_, i) {
              if (_showTyping && i == _history.length) {
                return const _ChatTypingIndicator();
              }
              return _AnimatedChatBubble(
                key: ValueKey('${_history[i].text}-$i-${_history[i].fromUser}'),
                bubble: _history[i],
              );
            },
          ),
        ),
        if (!done && !_awaitingContinue)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: canReply ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !canReply,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  children: [
                    for (var i = 0; i < options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ChoicePill(
                          label: options[i],
                          feedback: _wrong == i ? ExerciseFeedback.wrong : null,
                          onTap: () => _pick(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (_awaitingContinue)
          ClipRect(
            child: ExerciseFeedbackPanel(
              feedback: ExerciseFeedback.correct,
              onAction: () => widget.onDone(true),
            ),
          ),
        const SafeArea(top: false, child: SizedBox(height: 4)),
      ],
    );
  }
}

class _AnimatedChatBubble extends StatefulWidget {
  final _ChatBubble bubble;

  const _AnimatedChatBubble({super.key, required this.bubble});

  @override
  State<_AnimatedChatBubble> createState() => _AnimatedChatBubbleState();
}

class _AnimatedChatBubbleState extends State<_AnimatedChatBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(widget.bubble.fromUser ? 0.12 : -0.12, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final b = widget.bubble;
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Align(
          alignment: b.fromUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.7),
            decoration: BoxDecoration(
              color: b.fromUser ? AppColors.primary : colors.surface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppRadius.lg),
                topRight: const Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(b.fromUser ? AppRadius.lg : AppRadius.xs),
                bottomRight: Radius.circular(b.fromUser ? AppRadius.xs : AppRadius.lg),
              ),
              border: Border.all(color: b.fromUser ? AppColors.primary : colors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              b.text,
              style: TextStyle(
                color: b.fromUser ? Colors.white : colors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatTypingIndicator extends StatefulWidget {
  const _ChatTypingIndicator();

  @override
  State<_ChatTypingIndicator> createState() => _ChatTypingIndicatorState();
}

class _ChatTypingIndicatorState extends State<_ChatTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.lg),
            topRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.xs),
            bottomRight: Radius.circular(AppRadius.lg),
          ),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                final t = (_controller.value + i * 0.2) % 1.0;
                final scale = 0.65 + (t < 0.5 ? t : 1 - t) * 0.7;
                return Container(
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 5),
                  width: 7 * scale,
                  height: 7 * scale,
                  decoration: BoxDecoration(
                    color: colors.textHint,
                    shape: BoxShape.circle,
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
