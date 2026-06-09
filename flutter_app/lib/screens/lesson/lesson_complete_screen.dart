import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../models/progress.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/level_star_icon.dart';

class LessonCompleteScreen extends StatelessWidget {
  final LessonResult extra;
  const LessonCompleteScreen({super.key, required this.extra});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final pct = '${(extra.accuracy * 100).toStringAsFixed(0)}%';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.hPadding),
              child: Column(
                children: [
                  const Spacer(),

                  SizedBox(
                    height: 120,
                    child: Lottie.asset(
                      'assets/lottie/celebration.json',
                      repeat: false,
                      errorBuilder: (_, __, ___) => Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: colors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('🎉', style: TextStyle(fontSize: 40)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                  Text('Lesson complete!', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    _starHeadline(extra.stars),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                  ),

                  const SizedBox(height: 20),

                  _StarRow(stars: extra.stars),

                  const SizedBox(height: 24),

                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      children: [
                        _ResultRow(
                          label: 'Score',
                          value: '${extra.finalScore}',
                          valueColor: AppColors.primary,
                        ),
                        Divider(height: 1, indent: 16, color: colors.divider),
                        _ResultRow(label: 'XP earned', value: '+${extra.xpEarned}'),
                        Divider(height: 1, indent: 16, color: colors.divider),
                        _ResultRow(label: 'Accuracy', value: pct),
                        Divider(height: 1, indent: 16, color: colors.divider),
                        _ResultRow(label: 'New words', value: '${extra.wordsLearned}'),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: FilledButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Continue'),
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

String _starHeadline(int stars) {
  switch (stars) {
    case 3:
      return 'Perfect! Three stars earned';
    case 2:
      return 'Great work — two stars!';
    case 1:
      return 'Level cleared — one star';
    default:
      return 'Keep practicing!';
  }
}

/// Three stars that pop in one after another, filling the ones earned.
class _StarRow extends StatefulWidget {
  final int stars;
  const _StarRow({required this.stars});

  @override
  State<_StarRow> createState() => _StarRowState();
}

class _StarRowState extends State<_StarRow> with TickerProviderStateMixin {
  static const _count = 3;
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _scales;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      _count,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
      ),
    );
    _scales = _controllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.elasticOut))
        .toList();
    _playSequence();
  }

  Future<void> _playSequence() async {
    for (var i = 0; i < _count; i++) {
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
      _controllers[i].forward();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_count, (i) {
        final earned = i < widget.stars;
        final isMiddle = i == 1;
        final size = isMiddle ? 76.0 : 64.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: isMiddle ? 6 : 10),
          child: ScaleTransition(
            scale: _scales[i],
            child: Transform.translate(
              offset: Offset(0, isMiddle ? -8 : 0),
              child: LevelStarIcon(size: size, earned: earned),
            ),
          ),
        );
      }),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _ResultRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: valueColor ?? colors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}
