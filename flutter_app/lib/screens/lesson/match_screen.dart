import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/word.dart';
import '../../providers/levels_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/kurdish_text.dart';

class MatchScreen extends ConsumerStatefulWidget {
  final int levelId;
  const MatchScreen({super.key, required this.levelId});

  @override
  ConsumerState<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends ConsumerState<MatchScreen> {
  late List<Word> _roundWords;
  int? _selectedEnglish; // index into _roundWords
  final Set<int> _matched = {};
  int _matchedCount = 0;
  int _roundIndex = 0;
  bool _roundComplete = false;

  void _initRound(List<Word> all) {
    final start = _roundIndex * 4;
    final end = (start + 4).clamp(0, all.length);
    _roundWords = all.sublist(start, end);
    _shuffledKurdish = List.generate(_roundWords.length, (i) => i)..shuffle(Random());
    _selectedEnglish = null;
    _matched.clear();
    _matchedCount = 0;
    _roundComplete = false;
  }

  late List<int> _shuffledKurdish; // indices into _roundWords, shuffled

  void _tapEnglish(int index) {
    if (_matched.contains(index)) return;
    setState(() => _selectedEnglish = index);
  }

  void _tapKurdish(int shuffledIndex) {
    final wordIndex = _shuffledKurdish[shuffledIndex];
    if (_matched.contains(wordIndex)) return;
    if (_selectedEnglish == null) return;

    if (_selectedEnglish == wordIndex) {
      // Correct pair
      setState(() {
        _matched.add(wordIndex);
        _matchedCount++;
        _selectedEnglish = null;
        if (_matchedCount == _roundWords.length) _roundComplete = true;
      });
    } else {
      // Wrong — briefly flash then deselect
      setState(() => _selectedEnglish = null);
    }
  }

  void _nextRound(List<Word> all) {
    setState(() {
      _roundIndex++;
      _initRound(all);
    });
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(levelWordsProvider(widget.levelId));

    return wordsAsync.when(
      loading: () => const Scaffold(backgroundColor: AppColors.background, body: Center(child: CircularProgressIndicator(color: AppColors.primary))),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (words) {
        if (words.isEmpty) return const Scaffold(body: Center(child: Text('No words')));
        if (_roundIndex == 0 && _matched.isEmpty && !_roundComplete) _initRound(words);

        final maxRound = ((words.length - 1) ~/ 4) + 1;
        final isDone = _roundIndex >= maxRound;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentWidth),
                child: Column(
                  children: [
                    // ── Header ─────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(context.hPadding, 12, context.hPadding, 0),
                      child: Row(
                        children: [
                          GestureDetector(onTap: () => context.pop(), child: const Icon(Icons.close, color: AppColors.textSecondary)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              child: LinearProgressIndicator(
                                value: maxRound == 0 ? 0 : (_roundIndex + (_matchedCount / _roundWords.length)) / maxRound,
                                minHeight: 6,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('${_roundIndex + 1}', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(context.hPadding),
                        child: isDone
                            ? _CompletionView(onContinue: () => context.go('/'))
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Match the pairs', style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap an English word, then its Kurdish meaning',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 20),

                                  // Pair rows
                                  ..._roundWords.asMap().entries.map((e) {
                                    final i = e.key;
                                    final word = e.value;
                                    final kIndex = _shuffledKurdish.indexOf(i);
                                    final kurdishWord = _roundWords[_shuffledKurdish[kIndex]];
                                    final isMatched = _matched.contains(i);
                                    final isSelected = _selectedEnglish == i;

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        children: [
                                          // English tile
                                          Expanded(
                                            child: _PairTile(
                                              label: word.englishText,
                                              isSelected: isSelected,
                                              isMatched: isMatched,
                                              isRtl: false,
                                              onTap: () => _tapEnglish(i),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Kurdish tile (shuffled)
                                          Expanded(
                                            child: _PairTile(
                                              label: _roundWords[_shuffledKurdish[i]].kurdishText,
                                              isSelected: false,
                                              isMatched: _matched.contains(_shuffledKurdish[i]),
                                              isRtl: true,
                                              onTap: () => _tapKurdish(i),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),

                                  const Spacer(),

                                  // Match counter
                                  Center(
                                    child: Text(
                                      '$_matchedCount of ${_roundWords.length} matched',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  if (_roundComplete)
                                    FilledButton(
                                      onPressed: () => _nextRound(words),
                                      child: Text(_roundIndex + 1 >= maxRound ? 'Finish' : 'Next round'),
                                    ),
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

class _PairTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isMatched;
  final bool isRtl;
  final VoidCallback onTap;

  const _PairTile({
    required this.label,
    required this.isSelected,
    required this.isMatched,
    required this.isRtl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color textColor;

    if (isMatched) {
      bg = AppColors.primaryLight;
      border = AppColors.primary.withOpacity(0.4);
      textColor = AppColors.primary;
    } else if (isSelected) {
      bg = AppColors.primaryLight.withOpacity(0.6);
      border = AppColors.primary;
      textColor = AppColors.primary;
    } else {
      bg = AppColors.surface;
      border = AppColors.border;
      textColor = AppColors.textPrimary;
    }

    return GestureDetector(
      onTap: isMatched ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: isRtl
            ? KurdishText(kurdishText: label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textColor))
            : Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textColor)),
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  final VoidCallback onContinue;
  const _CompletionView({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle, color: AppColors.primary, size: 72),
        const SizedBox(height: 16),
        Text('All matched!', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 32),
        FilledButton(onPressed: onContinue, child: const Text('Continue')),
      ],
    );
  }
}
