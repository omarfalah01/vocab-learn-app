import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../models/progress.dart';
import '../../models/star_score.dart';
import '../../providers/auth_provider.dart';
import '../../providers/levels_provider.dart';
import '../../providers/review_provider.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import 'exercises/exercise_views.dart';
import 'lesson_session_queue.dart';

class ExerciseLessonScreen extends ConsumerStatefulWidget {
  final int levelId;
  const ExerciseLessonScreen({super.key, required this.levelId});

  @override
  ConsumerState<ExerciseLessonScreen> createState() =>
      _ExerciseLessonScreenState();
}

class _ExerciseLessonScreenState extends ConsumerState<ExerciseLessonScreen> {
  LessonSessionQueue? _session;
  List<Exercise>? _renderable;

  // Tracks how long the current question has been on screen, for the speed score.
  int? _timedPosition;
  DateTime _questionStart = DateTime.now();

  void _initSession(List<Exercise> all) {
    final renderable = <Exercise>[
      for (final ex in all)
        if (buildExerciseView(ex, onDone: (_) {}) != null) ex,
    ];
    _renderable = renderable;
    _session = LessonSessionQueue(renderable);
  }

  void _onChecked(bool correct) {
    final session = _session;
    if (session == null) return;
    final elapsedMs = DateTime.now().difference(_questionStart).inMilliseconds;
    session.onChecked(correct, elapsedMs: elapsedMs);
    // Update progress bar after the exercise paints its feedback state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _onLeave(bool correct) {
    final session = _session;
    if (session == null) return;
    session.onLeave(correct);
    _afterAdvance();
  }

  Future<void> _afterAdvance() async {
    final session = _session!;
    if (session.isFinished) {
      final total = session.totalUnique;
      final xpEarned = session.masteredCount * 10;

      final score = StarScore.from(
        scoredTotal: session.scoredTotal,
        scoredCorrect: session.scoredCorrect,
        averageSeconds: session.averageScoredSeconds,
      );

      try {
        await ref
            .read(apiClientProvider)
            .completeLevel(
              levelId: widget.levelId,
              xpEarned: xpEarned,
              stars: score.stars,
              score: score.finalScoreRounded,
            );
        ref.invalidate(dueReviewsProvider);
        ref.invalidate(meaningDueReviewsProvider);
        ref.invalidate(translationDueReviewsProvider);
        ref.invalidate(sectionsProvider);
      } catch (_) {}
      await ref.read(authStateProvider.notifier).refreshUser();

      if (!mounted) return;
      context.go(
        '/lesson/complete',
        extra: LessonResult(
          levelId: widget.levelId,
          xpEarned: xpEarned,
          wordsLearned: session.masteredCount,
          totalWords: total,
          accuracy: score.accuracy / 100,
          stars: score.stars,
          finalScore: score.finalScoreRounded,
          averageSeconds: score.averageSeconds,
        ),
      );
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(levelExercisesProvider(widget.levelId));

    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: exercisesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (e, _) => _Message(text: 'Could not load this lesson.\n$e'),
          data: (all) {
            if (_session == null || _renderable == null) {
              _initSession(all);
            }

            final session = _session!;
            final current = session.current;

            if (_renderable!.isEmpty) {
              return const _Message(text: 'This lesson has no activities yet.');
            }

            if (current == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            // Restart the per-question timer whenever a new step is shown.
            if (_timedPosition != session.position) {
              _timedPosition = session.position;
              _questionStart = DateTime.now();
            }

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentWidth),
                child: Column(
                  children: [
                    _TopBar(progress: session.progress),
                    Expanded(
                      child: _ExerciseTransitionSwitcher(
                        stepKey: session.position,
                        child: buildExerciseView(
                          current,
                          onChecked: _onChecked,
                          onDone: _onLeave,
                        )!,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Built once. `transitionBuilder` runs on every frame of every question
// change, and a CurvedAnimation constructed there would allocate — and attach
// a listener it never disposes — each of those frames.
final Animatable<double> _stepFade = CurveTween(curve: Curves.easeOutCubic);

final Animatable<Offset> _stepSlide = Tween<Offset>(
  begin: const Offset(0, 0.02),
  end: Offset.zero,
).chain(CurveTween(curve: Curves.easeOutCubic));

Widget _buildStepTransition(Widget child, Animation<double> animation) {
  return FadeTransition(
    opacity: animation.drive(_stepFade),
    child: SlideTransition(position: animation.drive(_stepSlide), child: child),
  );
}

/// Soft fade with a tiny upward drift between questions.
class _ExerciseTransitionSwitcher extends StatelessWidget {
  final int stepKey;
  final Widget child;

  const _ExerciseTransitionSwitcher({
    required this.stepKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        // Keep this short: the outgoing exercise (possibly holding a live
        // video/audio player) stays alive until the transition finishes.
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            fit: StackFit.expand,
            alignment: Alignment.topCenter,
            children: [
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          );
        },
        transitionBuilder: _buildStepTransition,
        child: KeyedSubtree(
          key: ValueKey<int>(stepKey),
          // Lets the fade composite as an opacity layer instead of doing a
          // full-height saveLayer on every frame of every question change.
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }
}

class _TopBar extends StatefulWidget {
  final double progress;
  const _TopBar({required this.progress});

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 500);

  late final AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
    _animation = AlwaysStoppedAnimation(widget.progress.clamp(0.0, 1.0));
  }

  @override
  void didUpdateWidget(_TopBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.progress.clamp(0.0, 1.0);
    if ((target - _animation.value).abs() < 0.001) return;

    _animation = Tween<double>(
      begin: _animation.value,
      end: target,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Icon(Icons.close, color: colors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: AnimatedBuilder(
                animation: _animation,
                builder: (_, __) => LinearProgressIndicator(
                  value: _animation.value,
                  minHeight: 8,
                  backgroundColor: colors.border,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  const _Message({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.school_outlined,
              size: 48,
              color: AppColors.primaryMid,
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
