import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/level.dart';
import '../../providers/levels_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levelsAsync = ref.watch(levelsProvider);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentWidth),
            child: CustomScrollView(
              slivers: [
                // ── Header ─────────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(context.hPadding, 20, context.hPadding, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_timeOfDay()} 👋',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (user != null)
                          _StreakBadge(streak: user.streak),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(context.hPadding, 6, context.hPadding, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, ${user?.name ?? 'Learner'}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Let\'s learn some English',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Level list ─────────────────────────────────────────────
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: context.hPadding),
                  sliver: levelsAsync.when(
                    loading: () => const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => SliverFillRemaining(
                      child: Center(child: Text('$e')),
                    ),
                    data: (levels) => SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final level = levels[i];
                          final isActive = user?.currentLevelId == level.id;
                          final isUnlocked = _isUnlocked(level, levels, user?.currentLevelId);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _LevelRow(
                              level: level,
                              isUnlocked: isUnlocked,
                              isActive: isActive,
                              wordsDone: isActive ? 9 : 0, // TODO: from progress
                              onTap: isUnlocked ? () => ctx.push('/lesson/${level.id}') : null,
                            ),
                          );
                        },
                        childCount: levels.length,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isUnlocked(Level level, List<Level> all, int? currentLevelId) {
    if (level.sortOrder == 1) return true;
    if (currentLevelId == null) return level.sortOrder == 1;
    final cur = all.firstWhere((l) => l.id == currentLevelId, orElse: () => all.first);
    return level.sortOrder <= cur.sortOrder + 1;
  }

  String _timeOfDay() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

// ── Streak badge ──────────────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            '$streak day streak',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.orange.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Level row card ────────────────────────────────────────────────────────────

class _LevelRow extends StatelessWidget {
  final Level level;
  final bool isUnlocked;
  final bool isActive;
  final int wordsDone;
  final VoidCallback? onTap;

  const _LevelRow({
    required this.level,
    required this.isUnlocked,
    required this.isActive,
    required this.wordsDone,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isUnlocked ? levelColor(level.code) : AppColors.textHint;
    final total = level.count?.words ?? 20;

    return Material(
      color: isActive ? AppColors.primaryLight.withOpacity(0.4) : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isActive ? AppColors.primary.withOpacity(0.3) : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Code badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Text(
                      level.code,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${level.code} · ${level.name}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isUnlocked ? AppColors.textPrimary : AppColors.textHint,
                      ),
                    ),
                  ),
                  if (!isUnlocked)
                    const Icon(Icons.lock_outline, size: 16, color: AppColors.textHint),
                ],
              ),

              // Progress bar (only for active level)
              if (isActive) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : wordsDone / total,
                    minHeight: 4,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$wordsDone / $total words',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
