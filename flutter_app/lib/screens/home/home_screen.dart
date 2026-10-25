import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/level.dart';
import '../../models/section.dart';
import '../../providers/levels_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/level_star_icon.dart';

/// Persists minimized section state while scrolling (list items are rebuilt off-screen).
final collapsedHomeSectionIdsProvider = StateProvider<Set<int>>((ref) => {});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(sectionsProvider);
    final user = ref.watch(authStateProvider.select((s) => s.valueOrNull));

    return ColoredBox(
      color: context.tabScaffoldColor,
      child: SafeArea(
        child: sectionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (sections) {
            final currentLevel = _findLevel(sections, user?.currentLevelId);
            final collapsedSectionIds = ref.watch(
              collapsedHomeSectionIdsProvider,
            );
            return CustomScrollView(
              slivers: [
                if (currentLevel != null)
                  SliverToBoxAdapter(
                    child: _LevelPrewarm(levelId: currentLevel.id),
                  ),
                SliverToBoxAdapter(
                  child: _HomeHero(
                    userName: user?.name ?? 'Learner',
                    currentLevel: currentLevel,
                    onContinue: currentLevel != null
                        ? () => _openLesson(context, ref, currentLevel.id)
                        : null,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    context.hPadding,
                    24,
                    context.hPadding,
                    48,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final section = sections[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < sections.length - 1 ? 32 : 0,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: context.contentWidth,
                            ),
                            child: _SectionCard(
                              section: section,
                              sectionIndex: index,
                              allSections: sections,
                              currentLevelId: user?.currentLevelId,
                              expanded: !collapsedSectionIds.contains(
                                section.id,
                              ),
                              onToggleExpanded: () {
                                ref
                                    .read(
                                      collapsedHomeSectionIdsProvider.notifier,
                                    )
                                    .update((ids) {
                                      final next = Set<int>.from(ids);
                                      if (next.contains(section.id)) {
                                        next.remove(section.id);
                                      } else {
                                        next.add(section.id);
                                      }
                                      return next;
                                    });
                              },
                              onLevelTap: (level) =>
                                  _openLesson(context, ref, level.id),
                            ),
                          ),
                        ),
                      );
                    }, childCount: sections.length),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Starts the level's network fetches before the route is pushed, so the fetch
/// overlaps the push transition instead of following it. `/lesson/:id` renders
/// exercises, so that is the request that actually has to be in flight —
/// warming only the word list left the lesson opening on a spinner.
void _openLesson(BuildContext context, WidgetRef ref, int levelId) {
  _warmLevel(ref, levelId);
  context.push('/lesson/$levelId');
}

/// Zero-sized: it exists only to kick off the current level's fetches once the
/// home list is mounted, so tapping Continue opens an already-loaded lesson.
/// A widget (rather than a call in `build`) because Riverpod forbids starting a
/// provider while the tree is still building.
class _LevelPrewarm extends ConsumerStatefulWidget {
  final int levelId;
  const _LevelPrewarm({required this.levelId});

  @override
  ConsumerState<_LevelPrewarm> createState() => _LevelPrewarmState();
}

class _LevelPrewarmState extends ConsumerState<_LevelPrewarm> {
  @override
  void initState() {
    super.initState();
    _warm();
  }

  @override
  void didUpdateWidget(covariant _LevelPrewarm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelId != widget.levelId) _warm();
  }

  void _warm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _warmLevel(ref, widget.levelId);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void _warmLevel(WidgetRef ref, int levelId) {
  // Ignore failures here: the screen's own watch surfaces the real error.
  ref.read(levelExercisesProvider(levelId).future).ignore();
  ref.read(levelWordsProvider(levelId).future).ignore();
}

String _timeOfDay() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

IconData _sectionIcon(int sortOrder) => switch (sortOrder) {
  1 => Icons.menu_book_rounded,
  2 => Icons.chat_bubble_outline_rounded,
  3 => Icons.flight_takeoff_rounded,
  _ => Icons.layers_rounded,
};

class _HomeHero extends StatelessWidget {
  final String userName;
  final Level? currentLevel;
  final VoidCallback? onContinue;

  const _HomeHero({
    required this.userName,
    required this.currentLevel,
    this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final firstName = userName.split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.contentWidth),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1E4D45), const Color(0xFF14302A)]
                    : [AppColors.primary, const Color(0xFF1C9E8C)],
              ),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -20,
                  right: -10,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.04 : 0.08,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -60,
                  left: -20,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.03 : 0.05,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${_timeOfDay()}, $firstName 🙌',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ready to learn?',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                              height: 1.1,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pick up where you left off!',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          height: 1.35,
                        ),
                      ),
                      if (currentLevel != null && onContinue != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF233B37)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            child: InkWell(
                              onTap: onContinue,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.sm,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.3,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Continue learning',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: colors.textSecondary,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.5,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${currentLevel!.code} · ${currentLevel!.name}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  color: colors.textPrimary,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: -0.3,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatefulWidget {
  final Section section;
  final int sectionIndex;
  final List<Section> allSections;
  final int? currentLevelId;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final void Function(Level level) onLevelTap;

  const _SectionCard({
    required this.section,
    required this.sectionIndex,
    required this.allSections,
    required this.currentLevelId,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onLevelTap,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard>
    with SingleTickerProviderStateMixin {
  static const _expandDuration = Duration(milliseconds: 420);

  late final AnimationController _expandController;
  late final CurvedAnimation _expandAnimation;
  late final CurvedAnimation _expandFade;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: _expandDuration,
      value: widget.expanded ? 1 : 0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    // Built here rather than in build(): a CurvedAnimation attaches a status
    // listener to its parent, so making one per rebuild both allocates and
    // piles up listeners on the controller.
    _expandFade = CurvedAnimation(
      parent: _expandController,
      curve: const Interval(0.15, 1, curve: Curves.easeOut),
      reverseCurve: const Interval(0, 0.7, curve: Curves.easeIn),
    );
  }

  @override
  void didUpdateWidget(covariant _SectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      if (widget.expanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    }
  }

  @override
  void dispose() {
    // CurvedAnimation holds a listener on its parent — dispose before it.
    _expandAnimation.dispose();
    _expandFade.dispose();
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final unlocked = _isSectionUnlocked(
      widget.section,
      widget.allSections,
      widget.currentLevelId,
    );
    final total = widget.section.levels.length;
    final step = _sectionProgressStep(
      widget.section,
      widget.allSections,
      widget.currentLevelId,
    );
    final complete = total > 0 && step >= total;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: unlocked ? 1 : 0.88,
      child: Container(
        clipBehavior:
            Clip.antiAlias, // Ensures the header background is clipped nicely
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: complete
                ? AppColors.easyText.withValues(alpha: 0.35)
                : unlocked
                ? AppColors.primary.withValues(alpha: 0.3)
                : colors.border.withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: [
            if (unlocked)
              BoxShadow(
                color: (isDark ? Colors.black : AppColors.primary).withValues(
                  alpha: isDark ? 0.3 : 0.12,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionHeader(
              section: widget.section,
              sectionIndex: widget.sectionIndex,
              allSections: widget.allSections,
              currentLevelId: widget.currentLevelId,
              unlocked: unlocked,
              complete: complete,
              expanded: widget.expanded,
              expandAnimation: _expandAnimation,
              onToggleExpanded: widget.onToggleExpanded,
            ),
            ClipRect(
              child: SizeTransition(
                sizeFactor: _expandAnimation,
                alignment: Alignment.topCenter,
                child: FadeTransition(
                  opacity: _expandFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 20),
                        child: _ZigzagLevelPath(
                          section: widget.section,
                          allSections: widget.allSections,
                          currentLevelId: widget.currentLevelId,
                          onLevelTap: widget.onLevelTap,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionExpandButton extends StatelessWidget {
  final bool expanded;
  final Animation<double> expandAnimation;
  final VoidCallback onPressed;
  final Color? iconColor;
  final Color? bgColor;

  const _SectionExpandButton({
    required this.expanded,
    required this.expandAnimation,
    required this.onPressed,
    this.iconColor,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: bgColor ?? colors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Tooltip(
          message: expanded ? 'Minimize section' : 'Expand section',
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: AnimatedBuilder(
              animation: expandAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: expandAnimation.value * 3.14159265,
                  child: child,
                );
              },
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 24,
                color: iconColor ?? colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final Section section;
  final int sectionIndex;
  final List<Section> allSections;
  final int? currentLevelId;
  final bool unlocked;
  final bool complete;
  final bool expanded;
  final Animation<double> expandAnimation;
  final VoidCallback onToggleExpanded;

  const _SectionHeader({
    required this.section,
    required this.sectionIndex,
    required this.allSections,
    required this.currentLevelId,
    required this.unlocked,
    required this.complete,
    required this.expanded,
    required this.expandAnimation,
    required this.onToggleExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final total = section.levels.length;
    final step = _sectionProgressStep(section, allSections, currentLevelId);
    final progress = total == 0 ? 0.0 : step / total;

    // Choose theme colors for header based on state
    final Color bgColor = complete
        ? AppColors.easy.withValues(alpha: 0.15)
        : unlocked
        ? AppColors.primary
        : colors.surfaceVariant.withValues(alpha: 0.6);

    final Color textColor = complete
        ? AppColors.easyText
        : unlocked
        ? Colors.white
        : colors.textHint;

    final Color subtitleColor = complete
        ? AppColors.easyText.withValues(alpha: 0.8)
        : unlocked
        ? Colors.white.withValues(alpha: 0.8)
        : colors.textHint;

    final progressColor = complete
        ? AppColors.easyText
        : const Color(0xFFFFC800);
    final progressBgColor = unlocked
        ? Colors.black.withValues(alpha: 0.15)
        : colors.border.withValues(alpha: 0.55);

    return Container(
      color: bgColor,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: complete
                            ? AppColors.easy.withValues(alpha: 0.2)
                            : unlocked
                            ? Colors.white.withValues(alpha: 0.15)
                            : colors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: complete
                              ? AppColors.easyText.withValues(alpha: 0.2)
                              : unlocked
                              ? Colors.white.withValues(alpha: 0.2)
                              : colors.border,
                        ),
                      ),
                      child: Icon(
                        complete
                            ? Icons.check_rounded
                            : unlocked
                            ? _sectionIcon(section.sortOrder)
                            : Icons.lock_outline_rounded,
                        size: 24,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Section ${sectionIndex + 1}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: subtitleColor,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            section.title,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  height: 1.15,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            complete
                                ? 'All levels complete'
                                : unlocked
                                ? '$total levels · ${step.clamp(0, total)} completed'
                                : 'Complete the previous section to unlock',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: subtitleColor,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (complete)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.easy.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Done',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.easyText,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    _SectionExpandButton(
                      expanded: expanded,
                      expandAnimation: expandAnimation,
                      onPressed: onToggleExpanded,
                      iconColor: textColor,
                      bgColor: unlocked
                          ? Colors.white.withValues(alpha: 0.1)
                          : colors.surface,
                    ),
                  ],
                ),
                if (unlocked) ...[
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: progressBgColor,
                      valueColor: AlwaysStoppedAnimation(progressColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ], // Stack
      ),
    );
  }
}

int _sectionProgressStep(
  Section section,
  List<Section> sections,
  int? currentLevelId,
) {
  if (section.levels.isEmpty) return 0;

  // Finished the entire course — all section bars full.
  if (currentLevelId == null) return section.levels.length;

  final current = _findLevel(sections, currentLevelId);
  if (current == null) return 0;

  if (current.sectionId == section.id) {
    // currentLevelId is the next level to play in this section.
    return (current.sortOrder - 1).clamp(0, section.levels.length);
  }

  final currentSection = sections.firstWhere((s) => s.id == current.sectionId);
  if (currentSection.sortOrder > section.sortOrder) {
    return section.levels.length;
  }

  return 0;
}

Level? _findLevel(List<Section> sections, int? levelId) {
  if (levelId == null) return null;
  for (final section in sections) {
    for (final level in section.levels) {
      if (level.id == levelId) return level;
    }
  }
  return null;
}

bool _isSectionUnlocked(
  Section section,
  List<Section> sections,
  int? currentLevelId,
) {
  if (section.sortOrder <= 1) return true;
  if (currentLevelId == null) return true;

  final current = _findLevel(sections, currentLevelId);
  if (current == null) return false;

  if (current.sectionId == section.id) return true;

  final currentSection = sections.firstWhere((s) => s.id == current.sectionId);
  if (currentSection.sortOrder > section.sortOrder) return true;
  if (currentSection.sortOrder < section.sortOrder) return false;

  final sectionIndex = sections.indexWhere((s) => s.id == section.id);
  if (sectionIndex <= 0) return true;

  final previous = sections[sectionIndex - 1];
  if (current.sectionId == previous.id) {
    final lastStep = previous.levels
        .map((l) => l.sortOrder)
        .reduce((a, b) => a > b ? a : b);
    return current.sortOrder > lastStep;
  }

  return currentSection.sortOrder > previous.sortOrder;
}

bool _isLevelUnlocked(
  Level level,
  Section section,
  List<Section> sections,
  int? currentLevelId,
) {
  if (currentLevelId == null) return true;
  if (!_isSectionUnlocked(section, sections, currentLevelId)) return false;

  final current = _findLevel(sections, currentLevelId);
  if (current == null) return level.sortOrder == 1;

  if (current.sectionId != section.id) {
    final currentSection = sections.firstWhere(
      (s) => s.id == current.sectionId,
    );
    if (currentSection.sortOrder > section.sortOrder) return true;

    final sectionIndex = sections.indexWhere((s) => s.id == section.id);
    if (sectionIndex <= 0) return false;

    final previous = sections[sectionIndex - 1];
    if (current.sectionId == previous.id) {
      final lastStep = previous.levels
          .map((l) => l.sortOrder)
          .reduce((a, b) => a > b ? a : b);
      return current.sortOrder > lastStep && level.sortOrder == 1;
    }

    return false;
  }

  return level.sortOrder <= current.sortOrder;
}

class _ZigzagLevelPath extends StatelessWidget {
  final Section section;
  final List<Section> allSections;
  final int? currentLevelId;
  final void Function(Level level) onLevelTap;

  const _ZigzagLevelPath({
    required this.section,
    required this.allSections,
    required this.currentLevelId,
    required this.onLevelTap,
  });

  List<Level> get levels => section.levels;

  static const _nodeSize = 72.0;
  static const _stepY = 118.0;
  static const _topInset = 14.0;

  /// Room below the last node for the label pill + star row (not just the circle).
  static const _bottomInset = 80.0;

  Offset _nodeCenter(int index, double width) {
    final x = index.isEven ? width * 0.28 : width * 0.72;
    final y = _topInset + _nodeSize / 2 + index * _stepY;
    return Offset(x, y);
  }

  double _pathHeight(List<Offset> centers) {
    if (centers.isEmpty) return 0;
    return centers.last.dy + _nodeSize / 2 + _bottomInset;
  }

  void _openLesson(Level level) => onLevelTap(level);

  @override
  Widget build(BuildContext context) {
    if (levels.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final centers = List.generate(
            levels.length,
            (i) => _nodeCenter(i, width),
          );
          final height = _pathHeight(centers);
          final sectionUnlocked = _isSectionUnlocked(
            section,
            allSections,
            currentLevelId,
          );

          return SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (levels.length > 1)
                  Positioned.fill(
                    // Isolated layer: the pulsing active node must not force
                    // the (expensive) dashed path to repaint every frame.
                    child: RepaintBoundary(
                      child: CustomPaint(
                        isComplex: true,
                        willChange: false,
                        painter: _SnakePathPainter(
                          nodeCenters: centers,
                          faded: !sectionUnlocked,
                        ),
                      ),
                    ),
                  ),
                for (var i = 0; i < levels.length; i++)
                  Builder(
                    builder: (context) {
                      final level = levels[i];
                      final isActive = currentLevelId == level.id;
                      final isUnlocked =
                          sectionUnlocked &&
                          _isLevelUnlocked(
                            level,
                            section,
                            allSections,
                            currentLevelId,
                          );
                      final center = centers[i];
                      const columnWidth = 168.0;

                      return Positioned(
                        left: center.dx - columnWidth / 2,
                        top: center.dy - _nodeSize / 2,
                        width: columnWidth,
                        child: RepaintBoundary(
                          child: _LevelNode(
                            level: level,
                            isUnlocked: isUnlocked,
                            isActive: isActive,
                            onTap: isUnlocked ? () => _openLesson(level) : null,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Compact 3-star rating shown under an unlocked level node. Earned stars are
/// gold; the rest are faint outlines. Locked levels show a lock icon instead.
class _LevelStars extends StatelessWidget {
  final int stars;
  const _LevelStars({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: LevelStarIcon(size: 24, earned: i < stars),
        );
      }),
    );
  }
}

class _SnakePathPainter extends CustomPainter {
  final List<Offset> nodeCenters;
  final bool faded;

  _SnakePathPainter({required this.nodeCenters, this.faded = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCenters.length < 2) return;

    // Use a thick "road" style
    final baseColor = faded
        ? AppColors.border.withValues(alpha: 0.5)
        : AppColors.primaryLight;
    final dashColor = faded
        ? Colors.transparent
        : AppColors.primaryMid.withValues(alpha: 0.3);

    final basePaint = Paint()
      ..color = baseColor
      ..strokeWidth = 24.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(nodeCenters.first.dx, nodeCenters.first.dy);

    for (var i = 1; i < nodeCenters.length; i++) {
      final prev = nodeCenters[i - 1];
      final curr = nodeCenters[i];
      final midY = (prev.dy + curr.dy) / 2;
      path.cubicTo(prev.dx, midY, curr.dx, midY, curr.dx, curr.dy);
    }

    // Draw solid road
    canvas.drawPath(path, basePaint);

    // Draw inner dashed lane if not faded
    if (!faded) {
      final dashPaint = Paint()
        ..color = dashColor
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      _drawDashedPath(canvas, path, dashPaint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 10.0;
    const dashSpace = 12.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SnakePathPainter oldDelegate) =>
      oldDelegate.faded != faded ||
      !listEquals(oldDelegate.nodeCenters, nodeCenters);
}

/// [AnimatedBuilder] that only subscribes while [animate] is true.
///
/// Most level nodes are never the active one. Leaving them attached to a
/// (stopped) animation still costs a listener registration per node and an
/// extra element in the tree for every rebuild of the home list; this builds
/// the same subtree once and leaves it alone.
class _MaybeAnimated extends StatelessWidget {
  final Listenable animation;
  final bool animate;
  final Widget child;
  final Widget Function(BuildContext context, Widget? child) builder;

  const _MaybeAnimated({
    required this.animation,
    required this.animate,
    required this.builder,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!animate) return builder(context, child);
    return AnimatedBuilder(
      animation: animation,
      builder: builder,
      child: child,
    );
  }
}

class _LevelNode extends StatefulWidget {
  final Level level;
  final bool isUnlocked;
  final bool isActive;
  final VoidCallback? onTap;

  const _LevelNode({
    required this.level,
    required this.isUnlocked,
    required this.isActive,
    this.onTap,
  });

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode>
    with SingleTickerProviderStateMixin {
  static const _nodeSize = 72.0;

  /// Layout footprint of the pulse ring — the ring scales inside it.
  static const _ringSlot = 96.0;

  late AnimationController _pulseController;
  late CurvedAnimation _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulse = CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut);
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _LevelNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) _syncPulse();
  }

  void _syncPulse() {
    if (widget.isActive) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final locked = !widget.isUnlocked;
    final accent = widget.isUnlocked
        ? levelColorForSortOrder(widget.level.sortOrder)
        : colors.textHint;
    final fillTop = widget.isActive ? AppColors.primary : accent;
    final fillBottom = Color.lerp(fillTop, Colors.black, 0.22)!;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MaybeAnimated(
          animation: _pulse,
          animate: widget.isActive,
          builder: (context, child) {
            final t = widget.isActive ? _pulse.value : 0.0;
            final ringSize = 88.0 + (t * 8);
            final glowBlur = 10.0 + (t * 18);
            final glowSpread = t * 3;
            final glowAlpha = 0.1 + (t * 0.22);

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (widget.isActive)
                  // Fixed-size slot + Transform: sizing the ring directly made
                  // the Stack (and the label column under it) re-lay-out on
                  // every frame of the pulse. Scaling is paint-only.
                  SizedBox(
                    width: _ringSlot,
                    height: _ringSlot,
                    child: Transform.scale(
                      scale: ringSize / _ringSlot,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(
                            alpha: 0.06 + t * 0.06,
                          ),
                          border: Border.all(
                            color: AppColors.primary.withValues(
                              alpha: 0.25 + t * 0.2,
                            ),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                Container(
                  width: _nodeSize,
                  height: _nodeSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: widget.isUnlocked
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [fillTop, fillBottom],
                          )
                        : null,
                    color: widget.isUnlocked ? null : colors.surface,
                    border: Border.all(
                      color: widget.isUnlocked
                          ? Colors.white.withValues(
                              alpha: widget.isActive ? 0.9 : 0.55,
                            )
                          : colors.border,
                      width: widget.isActive ? 4.0 : 3.0,
                    ),
                    boxShadow: [
                      // Hard 3D base shadow!
                      BoxShadow(
                        color: locked ? colors.border : fillBottom,
                        blurRadius: 0,
                        offset: const Offset(0, 6),
                      ),
                      // Glow if active
                      if (widget.isActive)
                        BoxShadow(
                          color: fillTop.withValues(alpha: glowAlpha + 0.12),
                          blurRadius: glowBlur,
                          spreadRadius: glowSpread,
                        ),
                      // Drop shadow below the 3D base
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: locked ? 0.04 : 0.12,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: child,
                ),
                if (widget.isActive)
                  Positioned(
                    // Constant offset: animating `top` dirties the Stack's
                    // layout each frame. The lift rides on the Transform below.
                    top: -(_nodeSize / 2) + 14,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..translateByDouble(0.0, -t * 1.5, 0.0, 1.0)
                        ..scaleByDouble(
                          1.0 + (t * 0.06),
                          1.0 + (t * 0.06),
                          1.0,
                          1.0,
                        ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.border, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(
                                alpha: 0.25 + t * 0.35,
                              ),
                              blurRadius: 6 + (t * 12),
                              spreadRadius: t * 1.5,
                              offset: Offset(0, 4 + (t * 4)),
                            ),
                          ],
                        ),
                        child: Text(
                          'START',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                                fontSize: 11,
                              ),
                        ),
                      ),
                    ),
                  ),
                if (locked)
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.border, width: 2),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: colors.textHint,
                      ),
                    ),
                  ),
              ],
            );
          },
          child: Text(
            widget.level.code,
            style: TextStyle(
              fontSize: widget.level.code.length > 2 ? 18 : 26,
              fontWeight: FontWeight.w900,
              color: widget.isUnlocked ? Colors.white : colors.textHint,
              letterSpacing: -1.0,
              shadows: widget.isUnlocked
                  ? [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 2,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.primary
                : widget.isUnlocked
                ? colors.surface
                : colors.surfaceVariant.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppRadius.lg), // squarer pill
            border: Border.all(
              color: widget.isActive
                  ? AppColors.primary
                  : widget.isUnlocked
                  ? colors.border
                  : colors.border.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              if (!locked)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Text(
            widget.level.name,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: widget.isActive
                  ? Colors.white
                  : widget.isUnlocked
                  ? colors.textPrimary
                  : colors.textHint,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!locked)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _LevelStars(stars: widget.level.stars),
          ),
      ],
    );

    if (locked) {
      content = Opacity(opacity: 0.72, child: content);
    }

    if (widget.onTap != null) {
      content = GestureDetector(onTap: widget.onTap, child: content);
    }

    return content;
  }
}
