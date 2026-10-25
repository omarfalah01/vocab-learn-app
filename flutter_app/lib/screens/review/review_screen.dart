import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/progress.dart';
import '../../providers/review_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import 'puzzles/review_puzzle_type.dart';

/// Puzzle picker hub — tap a puzzle to open its own practice session.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  int _countForType(
    ReviewPuzzleType type,
    List<ReviewItem> general,
    List<ReviewItem> meaning,
  ) {
    return type == ReviewPuzzleType.pickEnglish || type == ReviewPuzzleType.pickKurdish
        ? meaning.length
        : general.length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueAsync = ref.watch(dueReviewsProvider);
    final meaningAsync = ref.watch(meaningDueReviewsProvider);
    final colors = context.appColors;

    // Spin only on the very first load. A background refresh (after a lesson or
    // a practice session) keeps painting the last known counts, so returning to
    // this tab never flashes an empty screen.
    final general = dueAsync.valueOrNull;
    final meaning = meaningAsync.valueOrNull;
    if (general == null || meaning == null) {
      if (dueAsync.hasError) return Center(child: Text('${dueAsync.error}'));
      if (meaningAsync.hasError) return Center(child: Text('${meaningAsync.error}'));
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    final anyWords = general.isNotEmpty || meaning.isNotEmpty;

    return ColoredBox(
      color: context.tabScaffoldColor,
      child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(context.hPadding, 8, context.hPadding, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Word puzzles',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    !anyWords
                        ? 'Finish a level first to unlock words here.'
                        : 'Pick a puzzle — Meaning and Translation use watch & listen-word vocabulary.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  for (final type in ReviewPuzzleType.values) ...[
                    _PuzzleCard(
                      type: type,
                      wordCount: _countForType(type, general, meaning),
                      enabled: _countForType(type, general, meaning) > 0,
                      onTap: () => context.push('/review/play/${type.slug}'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!anyWords) ...[
                    const SizedBox(height: 4),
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
                          Icon(Icons.lightbulb_outline_rounded, size: 36, color: colors.textHint),
                          const SizedBox(height: 10),
                          Text(
                            'No vocabulary yet for practice. Finish at least one level on the home path. Meaning and Translation need watch or listen-word exercises with word and translation.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                  height: 1.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
    );
  }
}

class _PuzzleCard extends StatelessWidget {
  static const _cardHeight = 132.0;
  static const _cardTop = 12.0;

  final ReviewPuzzleType type;
  final int wordCount;
  final bool enabled;
  final VoidCallback onTap;

  const _PuzzleCard({
    required this.type,
    required this.wordCount,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = type.cardGradient;
    const cardBottom = _cardTop + _cardHeight;

    return SizedBox(
      height: cardBottom + 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: _cardTop,
            left: 0,
            right: 0,
            height: _cardHeight,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: enabled ? onTap : null,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: gradient,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: gradient.last.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      if (!enabled)
                        Positioned.fill(
                          child: ColoredBox(color: Colors.black.withValues(alpha: 0.28)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Art behind text — only the top may extend above the card.
          Positioned(
            top: _cardTop,
            right: 0,
            height: _cardHeight,
            width: type.artWidth,
            child: IgnorePointer(
              child: _PuzzleCardArt(type: type, cardHeight: _cardHeight),
            ),
          ),
          // Text on top so long titles are never covered by the illustration.
          Positioned(
            top: _cardTop,
            left: 0,
            right: 0,
            height: _cardHeight,
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  type == ReviewPuzzleType.trueOrFalse ? 12 : 14,
                  type.textInsetRight,
                  type == ReviewPuzzleType.trueOrFalse ? 12 : 14,
                ),
                child: _PuzzleCardText(
                  type: type,
                  wordCount: wordCount,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PuzzleCardText extends StatelessWidget {
  final ReviewPuzzleType type;
  final int wordCount;

  const _PuzzleCardText({
    required this.type,
    required this.wordCount,
  });

  @override
  Widget build(BuildContext context) {
    final isTrueFalse = type == ReviewPuzzleType.trueOrFalse;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            type.title,
            maxLines: type.title.contains('\n') ? 2 : 1,
            overflow: TextOverflow.visible,
            style: TextStyle(
              color: Colors.white,
              fontSize: isTrueFalse ? 23 : 24,
              fontWeight: FontWeight.w800,
              height: 1.0,
              letterSpacing: -0.3,
            ),
          ),
        ),
        SizedBox(height: isTrueFalse ? 3 : 4),
        Text(
          type.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
        if (wordCount > 0) ...[
          SizedBox(height: isTrueFalse ? 6 : 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              '$wordCount words',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PuzzleCardArt extends StatelessWidget {
  static const _topBleed = 56.0;

  final ReviewPuzzleType type;
  final double cardHeight;

  const _PuzzleCardArt({
    required this.type,
    required this.cardHeight,
  });

  @override
  Widget build(BuildContext context) {
    final asset = type.imageAsset;

    if (asset != null) {
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomRight,
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: Transform.translate(
              offset: Offset(type.artOffsetX, 0),
              child: Image.asset(
                asset,
                height: cardHeight + _topBleed,
                width: type.artWidth,
                fit: BoxFit.contain,
                alignment: type.artAlignment,
                filterQuality: FilterQuality.medium,
                cacheHeight: ((cardHeight + _topBleed) *
                        MediaQuery.devicePixelRatioOf(context))
                    .round(),
              ),
            ),
          ),
        ],
      );
    }

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 12, bottom: 8),
        child: Icon(
          type.icon,
          size: 64,
          color: Colors.white.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
