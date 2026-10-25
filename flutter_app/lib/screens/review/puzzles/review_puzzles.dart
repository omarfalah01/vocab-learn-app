import 'dart:math';

import 'package:flutter/material.dart';

import '../../../models/word.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/kurdish_text.dart';
import '../../lesson/exercises/exercise_kit.dart';
import 'review_puzzle_type.dart';

typedef PuzzleAnswered = void Function(bool correct);

/// Builds the active puzzle widget for one review word.
Widget buildReviewPuzzle({
  required ReviewPuzzleType type,
  required Word word,
  required List<Word> pool,
  required PuzzleAnswered onAnswered,
}) {
  return switch (type) {
    ReviewPuzzleType.unscramble => UnscramblePuzzle(word: word, onAnswered: onAnswered),
    ReviewPuzzleType.pickEnglish => PickEnglishPuzzle(word: word, pool: pool, onAnswered: onAnswered),
    ReviewPuzzleType.pickKurdish => PickKurdishPuzzle(word: word, pool: pool, onAnswered: onAnswered),
    ReviewPuzzleType.trueOrFalse => TrueOrFalsePuzzle(word: word, pool: pool, onAnswered: onAnswered),
  };
}

List<String> _distractors(Word word, List<Word> pool, String Function(Word) pick) {
  final correctNorm = pick(word).trim().toLowerCase();
  final seen = <String>{correctNorm};
  final others = <String>[];
  final shuffled = List<Word>.from(pool)..shuffle(Random());

  for (final candidate in shuffled) {
    final text = pick(candidate).trim();
    if (text.isEmpty) continue;
    final norm = text.toLowerCase();
    if (!seen.add(norm)) continue;
    others.add(text);
    if (others.length >= 3) break;
  }

  return others;
}

List<String> _uniqueChoiceOptions(String correct, List<String> distractors) {
  final seen = <String>{};
  final options = <String>[];

  for (final text in [correct, ...distractors]) {
    final norm = text.trim().toLowerCase();
    if (norm.isEmpty || !seen.add(norm)) continue;
    options.add(text.trim());
  }

  return options..shuffle(Random());
}

int _indexOfOption(List<String> options, String answer) {
  final norm = answer.trim().toLowerCase();
  return options.indexWhere((o) => o.trim().toLowerCase() == norm);
}

ExerciseFeedback? _mcChoiceFeedback({
  required bool checked,
  required int index,
  required int selected,
  required int correctIndex,
}) {
  if (!checked || correctIndex < 0) return null;

  final wasCorrect = selected == correctIndex;
  if (wasCorrect) {
    return index == selected ? ExerciseFeedback.correct : null;
  }
  if (index == correctIndex) return ExerciseFeedback.correct;
  if (index == selected) return ExerciseFeedback.wrong;
  return null;
}

// ── Unscramble (type the original word) ──────────────────────────────────────

class UnscramblePuzzle extends StatefulWidget {
  final Word word;
  final PuzzleAnswered onAnswered;

  const UnscramblePuzzle({super.key, required this.word, required this.onAnswered});

  @override
  State<UnscramblePuzzle> createState() => _UnscramblePuzzleState();
}

class _UnscramblePuzzleState extends State<UnscramblePuzzle> {
  late final String _scrambled;
  final _controller = TextEditingController();
  bool _checked = false;
  bool? _correct;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    final letters = widget.word.englishText.split('')..shuffle(Random());
    _scrambled = letters.join().toUpperCase();
    // Only rebuild when the empty/non-empty state flips, not on every keystroke.
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (_checked) {
      widget.onAnswered(_correct ?? false);
      return;
    }
    final answer = _controller.text.trim();
    final correct = answer.toLowerCase() == widget.word.englishText.toLowerCase();
    setState(() {
      _checked = true;
      _correct = correct;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final word = widget.word;

    return PuzzleBodyLayout(
      actionLabel: _checked ? 'Continue' : 'Check',
      actionEnabled: _checked || _hasText,
      onAction: _check,
      children: [
        Text(
          'Unscramble the letters',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        KurdishText(
          kurdishText: word.kurdishText,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
        ),
        if (word.englishExample != null) ...[
          const SizedBox(height: 10),
          Text(
            word.englishExample!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
        const SizedBox(height: 28),
        Center(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _scrambled.split('').map((ch) {
              return Container(
                width: 44,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
                ),
                child: Text(
                  ch,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: _controller,
          enabled: !_checked,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: 'Type the English word',
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          onSubmitted: (_) => _check(),
        ),
        if (_checked) ...[
          const SizedBox(height: 16),
          _FeedbackBanner(
            correct: _correct!,
            message: _correct! ? 'Nice — that\'s correct!' : 'Answer: ${word.englishText}',
          ),
        ],
      ],
    );
  }
}

// ── Pick English meaning ─────────────────────────────────────────────────────

class PickEnglishPuzzle extends StatefulWidget {
  final Word word;
  final List<Word> pool;
  final PuzzleAnswered onAnswered;

  const PickEnglishPuzzle({
    super.key,
    required this.word,
    required this.pool,
    required this.onAnswered,
  });

  @override
  State<PickEnglishPuzzle> createState() => _PickEnglishPuzzleState();
}

class _PickEnglishPuzzleState extends State<PickEnglishPuzzle> {
  late final List<String> _options;
  late final int _correctIndex;
  int? _selected;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    final wrong = _distractors(widget.word, widget.pool, (w) => w.englishText);
    _options = _uniqueChoiceOptions(widget.word.englishText, wrong);
    _correctIndex = _indexOfOption(_options, widget.word.englishText);
  }

  bool get _wasCorrect => _checked && _selected == _correctIndex && _correctIndex >= 0;

  void _check() {
    if (_selected == null) return;
    if (!_checked) {
      setState(() => _checked = true);
      return;
    }
    widget.onAnswered(_wasCorrect);
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    final selected = _selected ?? -1;

    return PuzzleBodyLayout(
      actionLabel: _checked ? 'Continue' : 'Check',
      actionEnabled: _selected != null,
      answerCorrect: _checked ? _wasCorrect : null,
      onAction: _check,
      feedbackBanner: _checked
          ? _FeedbackBanner(
              correct: _wasCorrect,
              message: _wasCorrect
                  ? '${word.englishText} is the English word.'
                  : 'The answer is ${word.englishText}.',
            )
          : null,
      children: [
        Text(
          'What is the English word?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        Center(
          child: KurdishText(
            kurdishText: word.kurdishText,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < _options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          ChoicePill(
            label: _options[i],
            selected: _selected == i && !_checked,
            feedback: _mcChoiceFeedback(
              checked: _checked,
              index: i,
              selected: selected,
              correctIndex: _correctIndex,
            ),
            onTap: _checked ? null : () => setState(() => _selected = i),
          ),
        ],
      ],
    );
  }
}

// ── Pick Kurdish translation ─────────────────────────────────────────────────

class PickKurdishPuzzle extends StatefulWidget {
  final Word word;
  final List<Word> pool;
  final PuzzleAnswered onAnswered;

  const PickKurdishPuzzle({
    super.key,
    required this.word,
    required this.pool,
    required this.onAnswered,
  });

  @override
  State<PickKurdishPuzzle> createState() => _PickKurdishPuzzleState();
}

class _PickKurdishPuzzleState extends State<PickKurdishPuzzle> {
  late final List<String> _options;
  late final int _correctIndex;
  int? _selected;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    final wrong = _distractors(widget.word, widget.pool, (w) => w.kurdishText);
    _options = _uniqueChoiceOptions(widget.word.kurdishText, wrong);
    _correctIndex = _indexOfOption(_options, widget.word.kurdishText);
  }

  bool get _wasCorrect => _checked && _selected == _correctIndex && _correctIndex >= 0;

  void _check() {
    if (_selected == null) return;
    if (!_checked) {
      setState(() => _checked = true);
      return;
    }
    widget.onAnswered(_wasCorrect);
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    final selected = _selected ?? -1;

    return PuzzleBodyLayout(
      actionLabel: _checked ? 'Continue' : 'Check',
      actionEnabled: _selected != null,
      answerCorrect: _checked ? _wasCorrect : null,
      onAction: _check,
      feedbackBanner: _checked
          ? _FeedbackBanner(
              correct: _wasCorrect,
              message: _wasCorrect
                  ? '${word.kurdishText} is the Kurdish word.'
                  : 'The answer is ${word.kurdishText}.',
            )
          : null,
      children: [
        Text(
          'What is the Kurdish word?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            word.englishText,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < _options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          ChoicePill(
            label: _options[i],
            kurdishLabel: true,
            selected: _selected == i && !_checked,
            feedback: _mcChoiceFeedback(
              checked: _checked,
              index: i,
              selected: selected,
              correctIndex: _correctIndex,
            ),
            onTap: _checked ? null : () => setState(() => _selected = i),
          ),
        ],
      ],
    );
  }
}

// ── True or false ────────────────────────────────────────────────────────────

class TrueOrFalsePuzzle extends StatefulWidget {
  final Word word;
  final List<Word> pool;
  final PuzzleAnswered onAnswered;

  const TrueOrFalsePuzzle({
    super.key,
    required this.word,
    required this.pool,
    required this.onAnswered,
  });

  @override
  State<TrueOrFalsePuzzle> createState() => _TrueOrFalsePuzzleState();
}

class _TrueOrFalsePuzzleState extends State<TrueOrFalsePuzzle> {
  late final bool _statementIsTrue;
  late final String _shownKurdish;
  bool? _pickedTrue;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _statementIsTrue = rng.nextBool();
    if (_statementIsTrue) {
      _shownKurdish = widget.word.kurdishText;
    } else {
      final others = widget.pool.where((w) => w.id != widget.word.id).toList()..shuffle(rng);
      _shownKurdish = others.isNotEmpty ? others.first.kurdishText : '${widget.word.kurdishText}؟';
    }
  }

  void _pick(bool value) {
    if (_checked) return;
    setState(() => _pickedTrue = value);
  }

  void _check() {
    if (_pickedTrue == null) return;
    if (!_checked) {
      setState(() => _checked = true);
      return;
    }
    final correct = _pickedTrue == _statementIsTrue;
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final word = widget.word;
    final correct = _pickedTrue == _statementIsTrue;

    return PuzzleBodyLayout(
      actionLabel: _checked ? 'Continue' : 'Check',
      actionEnabled: _pickedTrue != null,
      answerCorrect: _checked ? correct : null,
      onAction: _check,
      feedbackBanner: _checked
          ? _FeedbackBanner(
              correct: correct,
              message: correct ? 'Correct!' : '${word.englishText} means ${word.kurdishText}',
            )
          : null,
      children: [
        Text(
          'True or false?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surfaceVariant.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              Text(
                word.englishText,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text('means', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.textSecondary)),
              const SizedBox(height: 8),
              KurdishText(
                kurdishText: _shownKurdish,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _TrueFalseButton(
                label: 'True',
                icon: Icons.check_rounded,
                selected: _pickedTrue == true,
                feedback: _checked && _pickedTrue == true
                    ? (correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong)
                    : null,
                onTap: () => _pick(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TrueFalseButton(
                label: 'False',
                icon: Icons.close_rounded,
                selected: _pickedTrue == false,
                feedback: _checked && _pickedTrue == false
                    ? (correct ? ExerciseFeedback.correct : ExerciseFeedback.wrong)
                    : null,
                onTap: () => _pick(false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Shared chrome ────────────────────────────────────────────────────────────

/// Scrollable puzzle body with a pinned action button (keyboard-safe).
class PuzzleBodyLayout extends StatelessWidget {
  final List<Widget> children;
  final String actionLabel;
  final bool actionEnabled;
  final VoidCallback onAction;
  final Widget? feedbackBanner;
  final bool? answerCorrect;

  const PuzzleBodyLayout({
    super.key,
    required this.children,
    required this.actionLabel,
    required this.actionEnabled,
    required this.onAction,
    this.feedbackBanner,
    this.answerCorrect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        if (feedbackBanner != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: feedbackBanner!,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: _PrimaryAction(
            label: actionLabel,
            enabled: actionEnabled,
            answerCorrect: answerCorrect,
            onPressed: onAction,
          ),
        ),
      ],
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onPressed;
  final bool? answerCorrect;

  const _PrimaryAction({
    required this.label,
    required this.enabled,
    required this.onPressed,
    this.answerCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final bg = switch (answerCorrect) {
      true => AppColors.easyText,
      false => AppColors.againText,
      null => AppColors.primary,
    };

    return SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            disabledBackgroundColor: AppColors.primaryMid.withValues(alpha: 0.45),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
          onPressed: enabled ? onPressed : null,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  final bool correct;
  final String message;

  const _FeedbackBanner({required this.correct, required this.message});

  @override
  Widget build(BuildContext context) {
    final accent = correct ? AppColors.easyText : AppColors.againText;
    final bg = correct ? AppColors.easy : AppColors.again;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: context.isDarkMode ? 0.45 : 0.55),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent, width: 2),
      ),
      child: Row(
        children: [
          Icon(
            correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: accent,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct ? 'Correct!' : 'Incorrect',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrueFalseButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final ExerciseFeedback? feedback;
  final VoidCallback onTap;

  const _TrueFalseButton({
    required this.label,
    required this.icon,
    required this.selected,
    this.feedback,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Color border = colors.border;
    Color bg = colors.surface;
    Color fg = colors.textPrimary;

    if (feedback == ExerciseFeedback.correct) {
      border = AppColors.easyText;
      bg = AppColors.easy.withValues(alpha: 0.35);
      fg = AppColors.easyText;
    } else if (feedback == ExerciseFeedback.wrong) {
      border = AppColors.againText;
      bg = AppColors.again.withValues(alpha: 0.35);
      fg = AppColors.againText;
    } else if (selected) {
      border = AppColors.primary;
      bg = colors.selectedFill(Theme.of(context).brightness);
      fg = colors.selectedText(Theme.of(context).brightness);
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: border, width: selected || feedback != null ? 2 : 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: fg, size: 26),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
