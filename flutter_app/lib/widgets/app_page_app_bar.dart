import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'streak_bottom_sheet.dart';

/// Shared top bar for Home, Review, and Profile.
class AppPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int? streak;
  final int? xp;

  const AppPageAppBar({
    super.key,
    required this.title,
    this.streak,
    this.xp,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      backgroundColor: colors.barBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
      ),
      actions: [
        if (xp != null) _XpChip(xp: xp!),
        if (streak != null) ...[
          const SizedBox(width: 4),
          _StreakChip(streak: streak!),
        ],
        const SizedBox(width: 8),
      ],
    );
  }
}

class _XpChip extends StatelessWidget {
  final int xp;

  const _XpChip({required this.xp});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.barBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 18, color: Colors.amber.shade700),
          const SizedBox(width: 4),
          Text(
            '$xp',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  final int streak;

  const _StreakChip({required this.streak});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showStreakBottomSheet(
          context,
          currentStreak: streak,
          bestStreak: streak,
        ),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: colors.barBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$streak',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFE67E22),
                    ),
              ),
              const SizedBox(width: 4),
              Image.asset(kStreakAsset, width: 26, height: 26),
            ],
          ),
        ),
      ),
    );
  }
}
