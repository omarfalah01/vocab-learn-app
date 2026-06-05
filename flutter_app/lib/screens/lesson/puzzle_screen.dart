import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/word.dart';
import '../../providers/levels_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/kurdish_text.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  final int levelId;
  const PuzzleScreen({super.key, required this.levelId});

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  int _wordIndex = 0;
  final List<String> _placed = [];
  List<String> _shuffled = [];
  Word? _current;
  bool _answered = false;
  bool _correct = false;
  int _score = 0;

  void _initWord(Word word) {
    setState(() {
      _placed.clear();
      _answered = false;
      _correct = false;
      _current = word;
      final letters = word.englishText.toUpperCase().split('');
      _shuffled = List.from(letters)..shuffle(Random());
    });
  }

  void _placeLetter(String letter, int index) {
    if (_answered || _current == null) return;
    setState(() {
      _placed.add(letter);
      _shuffled.removeAt(index);
    });
    if (_placed.length == _current!.englishText.length) _checkAnswer();
  }

  void _removePlaced(int index) {
    if (_answered) return;
    setState(() {
      _shuffled.add(_placed[index]);
      _placed.removeAt(index);
    });
  }

  void _checkAnswer() {
    final isCorrect = _placed.join().toLowerCase() == _current!.englishText.toLowerCase();
    setState(() {
      _answered = true;
      _correct = isCorrect;
      if (isCorrect) _score++;
    });
  }

  void _next(List<Word> words) {
    if (_wordIndex + 1 >= words.length) {
      context.go('/');
      return;
    }
    _wordIndex++;
    _initWord(words[_wordIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(levelWordsProvider(widget.levelId));

    return wordsAsync.when(
      loading: () => const Scaffold(backgroundColor: AppColors.background, body: Center(child: CircularProgressIndicator(color: AppColors.primary))),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (words) {
        if (words.isEmpty) return const Scaffold(body: Center(child: Text('No words')));
        if (_current == null) _initWord(words[0]);
        final word = _current!;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentWidth),
                child: Column(
                  children: [
                    // ── Header ───────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(context.hPadding, 12, context.hPadding, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Icon(Icons.close, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              child: LinearProgressIndicator(
                                value: words.isEmpty ? 0 : (_wordIndex + 1) / words.length,
                                minHeight: 6,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('${_wordIndex + 1}', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(context.hPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Clue
                            Text('Build the word', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Text('🍎', style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    word.englishExample ?? 'a word in English',
                                    style: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            KurdishText(kurdishText: word.kurdishText, style: Theme.of(context).textTheme.bodyLarge),

                            const SizedBox(height: 32),

                            // Answer slots
                            Center(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.center,
                                children: List.generate(word.englishText.length, (i) {
                                  final filled = i < _placed.length;
                                  final borderColor = _answered
                                      ? (_correct ? AppColors.primary : Colors.red.shade300)
                                      : (filled ? AppColors.primary : AppColors.border);
                                  final bgColor = _answered
                                      ? (_correct ? AppColors.primaryLight : Colors.red.shade50)
                                      : (filled ? AppColors.primaryLight : AppColors.surface);

                                  return GestureDetector(
                                    onTap: filled && !_answered ? () => _removePlaced(i) : null,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      width: 42,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        border: Border.all(color: borderColor, width: 1.5),
                                        borderRadius: BorderRadius.circular(AppRadius.sm),
                                      ),
                                      alignment: Alignment.center,
                                      child: filled
                                          ? Text(_placed[i],
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                                color: _answered
                                                    ? (_correct ? AppColors.primary : Colors.red.shade700)
                                                    : AppColors.textPrimary,
                                              ))
                                          : null,
                                    ),
                                  );
                                }),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Feedback
                            if (_answered)
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _correct ? AppColors.primaryLight : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    _correct ? 'Correct! 🎉' : 'Answer: ${word.englishText.toUpperCase()}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: _correct ? AppColors.primary : Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ),

                            const Spacer(),

                            // Letter bank
                            if (!_answered) ...[
                              Center(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: _shuffled.asMap().entries.map((e) {
                                    return _LetterTile(
                                      letter: e.value,
                                      onTap: () => _placeLetter(e.value, e.key),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            if (_answered)
                              FilledButton(
                                onPressed: () => _next(words),
                                child: Text(_wordIndex + 1 >= words.length ? 'Finish' : 'Continue'),
                              ),

                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LetterTile extends StatelessWidget {
  final String letter;
  final VoidCallback onTap;
  const _LetterTile({required this.letter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border, width: 1.5),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        alignment: Alignment.center,
        child: Text(
          letter,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
