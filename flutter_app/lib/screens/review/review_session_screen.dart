import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/progress.dart';
import '../../models/word.dart';
import '../../providers/review_provider.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import 'puzzles/review_puzzle_type.dart';
import 'puzzles/review_puzzles.dart';

class ReviewSessionScreen extends ConsumerStatefulWidget {
  final ReviewPuzzleType puzzleType;

  const ReviewSessionScreen({super.key, required this.puzzleType});

  @override
  ConsumerState<ReviewSessionScreen> createState() =>
      _ReviewSessionScreenState();
}

String _meaningPairKey(String english, String kurdish) =>
    '${english.trim().toLowerCase()}\u0000${kurdish.trim()}';

List<ReviewItem> _dedupeSessionItems(
  List<ReviewItem> items, {
  required bool byEnglishAndKurdish,
}) {
  final seen = <String>{};
  final out = <ReviewItem>[];
  for (final item in items) {
    final key = byEnglishAndKurdish
        ? _meaningPairKey(item.word.englishText, item.word.kurdishText)
        : item.word.englishText.trim().toLowerCase();
    if (seen.add(key)) out.add(item);
  }
  return out;
}

class _ReviewSessionScreenState extends ConsumerState<ReviewSessionScreen> {
  List<ReviewItem> _items = [];
  List<Word> _pool = const [];
  int _index = 0;
  int _xpEarned = 0;
  bool _loading = true;
  String? _error;

  /// Set once any answer is saved. The Practice hub's due-review providers are
  /// kept alive, so they have to be told when this session made them stale —
  /// done once on exit rather than after every answer.
  bool _recordedProgress = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiClientProvider);
      final items = switch (widget.puzzleType) {
        ReviewPuzzleType.pickEnglish => await api.getDueReviews(
          puzzle: 'meaning',
        ),
        ReviewPuzzleType.pickKurdish => await api.getDueReviews(
          puzzle: 'translation',
        ),
        _ => await api.getDueReviews(),
      };
      if (!mounted) return;
      setState(() {
        _items = _dedupeSessionItems(
          items,
          byEnglishAndKurdish:
              widget.puzzleType == ReviewPuzzleType.pickEnglish ||
              widget.puzzleType == ReviewPuzzleType.pickKurdish,
        );
        // Computed once — building this list on every rebuild is wasted work.
        _pool = _items.map((i) => i.word).toList(growable: false);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _onAnswered(bool correct) async {
    if (_index >= _items.length) return;

    final wordId = _items[_index].word.id;
    try {
      final response = await ref
          .read(apiClientProvider)
          .recordProgress(wordId: wordId, rating: correct ? 4 : 0);
      if (!mounted) return;
      setState(() {
        _xpEarned += response.xpGain;
        _index++;
        _recordedProgress = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save progress: $e')));
    }
  }

  /// Refreshes the Practice hub's cached counts. Safe to call more than once —
  /// the flag makes every call after the first a no-op.
  void _flushProgress() {
    if (!_recordedProgress) return;
    _recordedProgress = false;
    ref.invalidate(dueReviewsProvider);
    ref.invalidate(meaningDueReviewsProvider);
    ref.invalidate(translationDueReviewsProvider);
  }

  void _exit() {
    _flushProgress();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final type = widget.puzzleType;

    return PopScope(
      // Covers the system/gesture back that never reaches [_exit].
      onPopInvokedWithResult: (didPop, _) => _flushProgress(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentWidth),
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : _error != null
                  ? Center(child: Text(_error!))
                  : _index >= _items.length
                  ? _SessionDoneView(
                      puzzleType: type,
                      completed: _index,
                      xpEarned: _xpEarned,
                      onBack: _exit,
                    )
                  : Column(
                      children: [
                        _SessionTopBar(
                          puzzleType: type,
                          progress: _items.isEmpty ? 0 : _index / _items.length,
                          remaining: _items.length - _index,
                          onClose: _exit,
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 320),
                            child: KeyedSubtree(
                              key: ValueKey(
                                '${_items[_index].word.id}-$_index',
                              ),
                              // Repaint boundary lets AnimatedSwitcher's fade
                              // composite instead of saveLayer-ing the whole
                              // puzzle on every frame.
                              child: RepaintBoundary(
                                child: buildReviewPuzzle(
                                  type: type,
                                  word: _items[_index].word,
                                  pool: _pool,
                                  onAnswered: _onAnswered,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionTopBar extends StatelessWidget {
  final ReviewPuzzleType puzzleType;
  final double progress;
  final int remaining;
  final VoidCallback onClose;

  const _SessionTopBar({
    required this.puzzleType,
    required this.progress,
    required this.remaining,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(context.hPadding, 8, context.hPadding, 8),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onClose,
                child: Icon(Icons.close, color: colors.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colors.border,
                    valueColor: AlwaysStoppedAnimation(puzzleType.accent),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$remaining',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionDoneView extends StatelessWidget {
  final ReviewPuzzleType puzzleType;
  final int completed;
  final int xpEarned;
  final VoidCallback onBack;

  const _SessionDoneView({
    required this.puzzleType,
    required this.completed,
    required this.xpEarned,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.all(context.hPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.easy.withValues(alpha: 0.35),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              size: 44,
              color: AppColors.easyText,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${puzzleType.title} complete!',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            '$completed words · +$xpEarned XP',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onBack,
              child: const Text('Back to puzzles'),
            ),
          ),
        ],
      ),
    );
  }
}
