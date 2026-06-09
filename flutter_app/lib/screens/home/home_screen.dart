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
    final user = ref.watch(authStateProvider).valueOrNull;

    return ColoredBox(
      color: context.tabScaffoldColor,
      child: SafeArea(
        child: sectionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (sections) {
            final currentLevel = _findLevel(sections, user?.currentLevelId);
            final collapsedSectionIds = ref.watch(collapsedHomeSectionIdsProvider);
            return CustomScrollView(
              slivers: [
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
                    8,
                    context.hPadding,
                    40,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final section = sections[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < sections.length - 1 ? 20 : 0,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: context.contentWidth),
                              child: _SectionCard(
                                section: section,
                                sectionIndex: index,
                                allSections: sections,
                                currentLevelId: user?.currentLevelId,
                                expanded: !collapsedSectionIds.contains(section.id),
                                onToggleExpanded: () {
                                  ref.read(collapsedHomeSectionIdsProvider.notifier).update((ids) {
                                    final next = Set<int>.from(ids);
                                    if (next.contains(section.id)) {
                                      next.remove(section.id);
                                    } else {
                                      next.add(section.id);
                                    }
                                    return next;
                                  });
                                },
                                onLevelTap: (level) => _openLesson(context, ref, level.id),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: sections.length,
                    ),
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

void _openLesson(BuildContext context, WidgetRef ref, int levelId) {
  ref.read(levelWordsProvider(levelId).future);
  context.push('/lesson/$levelId');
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
                    ? [
                        const Color(0xFF1A3D38),
                        const Color(0xFF0F2824),
                        const Color(0xFF162220),
                      ]
                    : [
                        AppColors.primary,
                        const Color(0xFF239688),
                        const Color(0xFF1E8578),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.35),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -30,
                  right: -20,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.1),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  left: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: isDark ? 0.03 : 0.07),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_timeOfDay()}, $firstName 👋',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ready to learn?',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.15,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pick up where you left off or explore a new path.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                      if (currentLevel != null && onContinue != null) ...[
                        const SizedBox(height: 18),
                        Material(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          elevation: 0,
                          child: InkWell(
                            onTap: onContinue,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: AppColors.primary,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Continue learning',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                color: colors.textSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${currentLevel!.code} · ${currentLevel!.name}',
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                color: colors.textPrimary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right_rounded, color: colors.textHint),
                                ],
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

class _SectionCardState extends State<_SectionCard> with SingleTickerProviderStateMixin {
  static const _expandDuration = Duration(milliseconds: 420);

  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;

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
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final unlocked = _isSectionUnlocked(widget.section, widget.allSections, widget.currentLevelId);
    final total = widget.section.levels.length;
    final step = _sectionProgressStep(widget.section, widget.allSections, widget.currentLevelId);
    final complete = total > 0 && step >= total;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: unlocked ? 1 : 0.88,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: complete
                ? AppColors.easyText.withValues(alpha: 0.35)
                : unlocked
                    ? colors.border
                    : colors.border.withValues(alpha: 0.6),
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppColors.primary).withValues(alpha: isDark ? 0.25 : 0.07),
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
                  opacity: CurvedAnimation(
                    parent: _expandController,
                    curve: const Interval(0.15, 1, curve: Curves.easeOut),
                    reverseCurve: const Interval(0, 0.7, curve: Curves.easeIn),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        color: colors.divider,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 20),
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

  const _SectionExpandButton({
    required this.expanded,
    required this.expandAnimation,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.surfaceVariant,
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
                size: 22,
                color: colors.textSecondary,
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
    final progressColor = complete ? AppColors.easyText : const Color(0xFFFFC800);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: complete
                      ? AppColors.easy.withValues(alpha: 0.35)
                      : unlocked
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: complete
                        ? AppColors.easyText.withValues(alpha: 0.4)
                        : unlocked
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : colors.border,
                  ),
                ),
                child: Icon(
                  complete
                      ? Icons.check_rounded
                      : unlocked
                          ? _sectionIcon(section.sortOrder)
                          : Icons.lock_outline_rounded,
                  size: 22,
                  color: complete
                      ? AppColors.easyText
                      : unlocked
                          ? AppColors.primary
                          : colors.textHint,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Section ${sectionIndex + 1}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      section.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            height: 1.2,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      complete
                          ? 'All levels complete'
                          : unlocked
                              ? '$total levels · ${step.clamp(0, total)} completed'
                              : 'Complete the previous section to unlock',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              if (complete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.easy.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Done',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.easyText,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              const SizedBox(width: 8),
              _SectionExpandButton(
                expanded: expanded,
                expandAnimation: expandAnimation,
                onPressed: onToggleExpanded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: colors.border.withValues(alpha: 0.55),
              valueColor: AlwaysStoppedAnimation(progressColor),
            ),
          ),
        ],
      ),
    );
  }
}

int _sectionProgressStep(Section section, List<Section> sections, int? currentLevelId) {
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

bool _isSectionUnlocked(Section section, List<Section> sections, int? currentLevelId) {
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
    final lastStep = previous.levels.map((l) => l.sortOrder).reduce((a, b) => a > b ? a : b);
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
    final currentSection = sections.firstWhere((s) => s.id == current.sectionId);
    if (currentSection.sortOrder > section.sortOrder) return true;

    final sectionIndex = sections.indexWhere((s) => s.id == section.id);
    if (sectionIndex <= 0) return false;

    final previous = sections[sectionIndex - 1];
    if (current.sectionId == previous.id) {
      final lastStep = previous.levels.map((l) => l.sortOrder).reduce((a, b) => a > b ? a : b);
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
          final centers = List.generate(levels.length, (i) => _nodeCenter(i, width));
          final height = _pathHeight(centers);
          final sectionUnlocked = _isSectionUnlocked(section, allSections, currentLevelId);

          return SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (levels.length > 1)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SnakePathPainter(
                        nodeCenters: centers,
                        faded: !sectionUnlocked,
                      ),
                    ),
                  ),
                for (var i = 0; i < levels.length; i++)
                  Builder(
                    builder: (context) {
                      final level = levels[i];
                      final isActive = currentLevelId == level.id;
                      final isUnlocked =
                          sectionUnlocked && _isLevelUnlocked(level, section, allSections, currentLevelId);
                      final center = centers[i];
                      const columnWidth = 168.0;

                      return Positioned(
                        left: center.dx - columnWidth / 2,
                        top: center.dy - _nodeSize / 2,
                        width: columnWidth,
                        child: _LevelNode(
                          level: level,
                          isUnlocked: isUnlocked,
                          isActive: isActive,
                          onTap: isUnlocked ? () => _openLesson(level) : null,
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

  _SnakePathPainter({
    required this.nodeCenters,
    this.faded = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCenters.length < 2) return;

    final paint = Paint()
      ..color = AppColors.primaryMid.withValues(alpha: faded ? 0.38 : 0.5)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(nodeCenters.first.dx, nodeCenters.first.dy);

    for (var i = 1; i < nodeCenters.length; i++) {
      final prev = nodeCenters[i - 1];
      final curr = nodeCenters[i];
      final midY = (prev.dy + curr.dy) / 2;
      path.cubicTo(prev.dx, midY, curr.dx, midY, curr.dx, curr.dy);
    }

    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 7.0;
    const dashSpace = 6.0;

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
      oldDelegate.nodeCenters != nodeCenters || oldDelegate.faded != faded;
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

class _LevelNodeState extends State<_LevelNode> with SingleTickerProviderStateMixin {
  static const _nodeSize = 72.0;

  late AnimationController _pulseController;
  late Animation<double> _pulse;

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
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final locked = !widget.isUnlocked;
    final accent = widget.isUnlocked ? levelColorForSortOrder(widget.level.sortOrder) : colors.textHint;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final t = widget.isActive ? _pulse.value : 0.0;
            final ringSize = 88.0 + (t * 8);
            final glowBlur = 10.0 + (t * 18);
            final glowSpread = t * 3;
            final glowAlpha = 0.1 + (t * 0.22);
            final shadowBlur = 8.0 + (t * 16);
            final shadowOffsetY = 3.0 + (t * 7);

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (widget.isActive)
                  Container(
                    width: ringSize,
                    height: ringSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.06 + t * 0.06),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25 + t * 0.2),
                        width: 2,
                      ),
                    ),
                  ),
                Container(
                  width: _nodeSize,
                  height: _nodeSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface,
                    border: Border.all(
                      color: widget.isActive
                          ? AppColors.primary
                          : widget.isUnlocked
                              ? accent.withValues(alpha: 0.45)
                              : colors.border,
                      width: widget.isActive ? 3.5 : 2,
                    ),
                    boxShadow: widget.isActive
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: glowAlpha),
                              blurRadius: glowBlur,
                              spreadRadius: glowSpread,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06 + t * 0.06),
                              blurRadius: shadowBlur,
                              offset: Offset(0, shadowOffsetY),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: locked ? 0.03 : 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  alignment: Alignment.center,
                  child: child,
                ),
                if (widget.isActive)
                  Positioned(
                    top: -(_nodeSize / 2) + 14 - (t * 1.5),
                    child: Transform.scale(
                      scale: 1.0 + (t * 0.06),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25 + t * 0.35),
                              blurRadius: 6 + (t * 12),
                              spreadRadius: t * 1.5,
                              offset: Offset(0, 2 + (t * 4)),
                            ),
                          ],
                        ),
                        child: Text(
                          'NEXT',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                fontSize: 10,
                              ),
                        ),
                      ),
                    ),
                  ),
                if (locked)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.border),
                      ),
                      child: Icon(Icons.lock, size: 12, color: colors.textHint),
                    ),
                  ),
              ],
            );
          },
          child: Text(
            widget.level.code,
            style: TextStyle(
              fontSize: widget.level.code.length > 2 ? 16 : 22,
              fontWeight: FontWeight.w800,
              color: widget.isUnlocked ? accent : colors.textHint,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.primary
                : widget.isUnlocked
                    ? colors.surface
                    : colors.surfaceVariant.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: widget.isActive
                  ? AppColors.primary
                  : widget.isUnlocked
                      ? colors.border
                      : colors.border.withValues(alpha: 0.6),
            ),
            boxShadow: [
              if (!locked)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Text(
            '${widget.level.code} · ${widget.level.name}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: widget.isActive
                      ? Colors.white
                      : widget.isUnlocked
                          ? colors.textPrimary
                          : colors.textHint,
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.lock_outline, size: 14, color: colors.textHint),
          )
        else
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
