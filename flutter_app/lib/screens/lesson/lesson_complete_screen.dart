import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../models/progress.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';

class LessonCompleteScreen extends StatelessWidget {
  final LessonResult extra;
  const LessonCompleteScreen({super.key, required this.extra});

  @override
  Widget build(BuildContext context) {
    final pct = '${(extra.accuracy * 100).toStringAsFixed(0)}%';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.hPadding),
              child: Column(
                children: [
                  const Spacer(),

                  // Celebration graphic
                  SizedBox(
                    height: 140,
                    child: Lottie.asset(
                      'assets/lottie/celebration.json',
                      repeat: false,
                      errorBuilder: (_, __, ___) => Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('🎉', style: TextStyle(fontSize: 42)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text('Lesson complete!', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'A1 · Food & Drink', // TODO: inject lesson name
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 32),

                  // Stats card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _ResultRow(label: 'XP earned', value: '+${extra.xpEarned}', valueColor: AppColors.primary),
                        const Divider(height: 1, indent: 16),
                        _ResultRow(label: 'Accuracy', value: pct),
                        const Divider(height: 1, indent: 16),
                        _ResultRow(label: 'New words', value: '${extra.wordsLearned}'),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Continue button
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

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _ResultRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
