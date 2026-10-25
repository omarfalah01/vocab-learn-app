import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const kStreakAsset = 'assets/images/streak.png';

void showStreakBottomSheet(
  BuildContext context, {
  required int currentStreak,
  required int bestStreak,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _StreakBottomSheet(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
    ),
  );
}

class _StreakBottomSheet extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;

  const _StreakBottomSheet({
    required this.currentStreak,
    required this.bestStreak,
  });

  List<bool> _weekActivity(int streak) {
    final now = DateTime.now();
    final todayIdx = now.weekday == 7 ? 0 : now.weekday;
    final active = List.filled(7, false);
    for (var i = 0; i < streak && todayIdx - i >= 0; i++) {
      active[todayIdx - i] = true;
    }
    return active;
  }

  @override
  Widget build(BuildContext context) {
    final weekActive = _weekActivity(currentStreak);
    const dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.paddingOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Close',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          Text(
            'Current streak',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$currentStreak',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
              ),
              const SizedBox(width: 8),
              const _StreakImage(size: 52),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Best streak',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$bestStreak',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(width: 6),
              const _StreakImage(size: 28),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final active = weekActive[index];
              return Column(
                children: [
                  Text(
                    dayLabels[index],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: active ? AppColors.textPrimary : AppColors.textHint,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _StreakImage(size: 22, dimmed: !active),
                ],
              );
            }),
          ),
          const SizedBox(height: 16),
          Text(
            currentStreak > 0
                ? 'Keep learning every day to grow your streak.'
                : 'Complete a lesson today to start your streak.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// Streak flame decoded at display size; dimming is baked into the image
/// tint instead of an Opacity layer.
class _StreakImage extends StatelessWidget {
  final double size;
  final bool dimmed;

  const _StreakImage({required this.size, this.dimmed = false});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      kStreakAsset,
      width: size,
      height: size,
      cacheWidth: (size * dpr).round(),
      color: dimmed ? Colors.white.withValues(alpha: 0.35) : null,
      colorBlendMode: dimmed ? BlendMode.modulate : null,
    );
  }
}
