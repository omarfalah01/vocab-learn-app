import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/word.dart';
import '../../providers/review_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/kurdish_text.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(reviewSessionProvider);
    final notifier = ref.read(reviewSessionProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentWidth),
            child: Column(
              children: [
                // ── Header ─────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(context.hPadding, 16, context.hPadding, 0),
                  child: sessionAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (item) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Review', style: Theme.of(context).textTheme.titleMedium),
                        if (item != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              '${notifier.completedCount + 1} due',
                              style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Progress bar
                sessionAsync.maybeWhen(
                  data: (item) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.hPadding, vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: 0.4, // TODO: actual progress
                        minHeight: 4,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),

                Expanded(
                  child: sessionAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    error: (e, _) => Center(child: Text('$e')),
                    data: (item) {
                      if (item == null) {
                        return _DoneView(
                          xpEarned: notifier.totalXp,
                          completed: notifier.completedCount,
                        );
                      }
                      return _FlashcardView(word: item.word);
                    },
                  ),
                ),

                // ── Rating buttons ─────────────────────────────────────
                sessionAsync.maybeWhen(
                  data: (item) => item != null
                      ? _RatingBar(onRate: (r) => notifier.rate(r))
                      : const SizedBox.shrink(),
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Flashcard ─────────────────────────────────────────────────────────────────

class _FlashcardView extends StatefulWidget {
  final Word word;
  const _FlashcardView({required this.word});

  @override
  State<_FlashcardView> createState() => _FlashcardViewState();
}

class _FlashcardViewState extends State<_FlashcardView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _anim = Tween<double>(begin: 0, end: pi).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(_FlashcardView old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) {
      _ctrl.reset();
      _flipped = false;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _flip() {
    _flipped ? _ctrl.reverse() : _ctrl.forward();
    setState(() => _flipped = !_flipped);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.hPadding, vertical: 8),
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, __) {
            final isFront = _anim.value < pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(_anim.value),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                padding: const EdgeInsets.all(32),
                child: isFront
                    ? _FrontFace(word: widget.word)
                    : Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(pi),
                        child: _BackFace(word: widget.word),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  final Word word;
  const _FrontFace({required this.word});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.englishText,
          style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        KurdishText(kurdishText: word.kurdishText, style: Theme.of(context).textTheme.headlineSmall),
        if (word.englishExample != null) ...[
          const SizedBox(height: 20),
          Text(
            word.englishExample!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: 24),
        Text('tap card to flip', style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _BackFace extends StatelessWidget {
  final Word word;
  const _BackFace({required this.word});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (word.phonetic != null)
          Text(word.phonetic!, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text(
          word.englishText,
          style: Theme.of(context).textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        KurdishText(kurdishText: word.kurdishText, style: Theme.of(context).textTheme.headlineMedium),
        if (word.englishExample != null) ...[
          const SizedBox(height: 20),
          Text(word.englishExample!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (word.kurdishExample != null) ...[
            const SizedBox(height: 6),
            KurdishText(kurdishText: word.kurdishExample!, style: Theme.of(context).textTheme.bodyMedium, isExample: true),
          ],
        ],
      ],
    );
  }
}

// ── Rating bar ────────────────────────────────────────────────────────────────

class _RatingBar extends StatelessWidget {
  final void Function(int) onRate;
  const _RatingBar({required this.onRate});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(context.hPadding, 8, context.hPadding, 20),
        child: Row(
          children: [
            _RatingBtn(label: 'Again', bg: AppColors.again, textColor: AppColors.againText, onTap: () => onRate(0)),
            const SizedBox(width: 10),
            _RatingBtn(label: 'Good', bg: AppColors.good, textColor: AppColors.goodText, onTap: () => onRate(3)),
            const SizedBox(width: 10),
            _RatingBtn(label: 'Easy', bg: AppColors.easy, textColor: AppColors.easyText, onTap: () => onRate(5)),
          ],
        ),
      ),
    );
  }
}

class _RatingBtn extends StatelessWidget {
  final String label;
  final Color bg;
  final Color textColor;
  final VoidCallback onTap;
  const _RatingBtn({required this.label, required this.bg, required this.textColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
        ),
      ),
    );
  }
}

// ── Done view ─────────────────────────────────────────────────────────────────

class _DoneView extends StatelessWidget {
  final int xpEarned;
  final int completed;
  const _DoneView({required this.xpEarned, required this.completed});

  @override
  Widget build(BuildContext context) {
    if (completed == 0) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('No reviews due!', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Come back tomorrow.', style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('✅', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        Text('Session done!', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Reviewed $completed words · +$xpEarned XP', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
