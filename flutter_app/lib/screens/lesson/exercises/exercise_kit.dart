import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/kurdish_text.dart';

/// Called by an exercise when the learner finishes it.
typedef ExerciseDone = void Function(bool correct);

/// Called when the learner taps Check (before Continue / Next).
typedef ExerciseChecked = void Function(bool correct);

enum ExerciseFeedback { correct, wrong }

/// Reads a string list out of a JSON value, tolerating null / wrong types.
List<String> asStringList(dynamic value) {
  if (value is List) {
    return value.map((e) => e?.toString() ?? '').toList();
  }
  return const [];
}

String? asString(dynamic value) {
  if (value == null) return null;
  final s = value.toString();
  return s.isEmpty ? null : s;
}

int asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

// Built once: `transitionBuilder` is invoked on every frame of the check/
// feedback swap, and a CurvedAnimation made there leaks a listener per frame.
final Animatable<Offset> _bottomPanelSlide = Tween<Offset>(
  begin: const Offset(0, 1),
  end: Offset.zero,
).chain(CurveTween(curve: Curves.easeOutCubic));

Widget _slideUpFromBottom(Widget child, Animation<double> animation) {
  return SlideTransition(
    position: animation.drive(_bottomPanelSlide),
    child: child,
  );
}

/// Standard layout for an exercise: scrollable content + Check, or feedback panel.
class ExerciseShell extends StatelessWidget {
  final Widget child;
  final String primaryLabel;
  final bool primaryEnabled;
  final ExerciseFeedback? feedback;
  final VoidCallback? onPrimary;

  /// Pinned above the check button (e.g. on-screen spelling keyboard).
  final Widget? pinnedBottom;

  const ExerciseShell({
    super.key,
    required this.child,
    required this.primaryLabel,
    required this.primaryEnabled,
    required this.onPrimary,
    this.feedback,
    this.pinnedBottom,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: child,
          ),
        ),
        if (pinnedBottom != null) pinnedBottom!,
        ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.hardEdge,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            transitionBuilder: _slideUpFromBottom,
            child: feedback != null
                ? ExerciseFeedbackPanel(
                    key: ValueKey(feedback),
                    feedback: feedback!,
                    onAction: onPrimary,
                  )
                : _ExerciseCheckButton(
                    key: const ValueKey('check'),
                    label: primaryLabel,
                    enabled: primaryEnabled,
                    onPressed: onPrimary,
                  ),
          ),
        ),
      ],
    );
  }
}

class _ExerciseCheckButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback? onPressed;

  const _ExerciseCheckButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primaryMid.withValues(
                alpha: 0.45,
              ),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            onPressed: enabled ? onPressed : null,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExerciseFeedbackPanel extends StatelessWidget {
  final ExerciseFeedback feedback;
  final VoidCallback? onAction;

  const ExerciseFeedbackPanel({
    super.key,
    required this.feedback,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final correct = feedback == ExerciseFeedback.correct;
    final accent = correct ? AppColors.easyText : AppColors.againText;
    final accentSoft = correct ? AppColors.easy : AppColors.again;

    return Material(
      color: colors.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: accent, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.12),
                        border: Border.all(color: accent, width: 2.5),
                      ),
                      child: Icon(
                        correct ? Icons.check_rounded : Icons.close_rounded,
                        color: accent,
                        size: 22,
                        weight: 700,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        correct ? 'Correct' : 'Incorrect',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: accent,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!correct) ...[
                  const SizedBox(height: 10),
                  Text(
                    'You\'ll see this one again soon.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style:
                        FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ).copyWith(
                          overlayColor: WidgetStateProperty.all(
                            accentSoft.withValues(alpha: 0.35),
                          ),
                        ),
                    onPressed: onAction,
                    child: Text(
                      correct ? 'Next' : 'Continue',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: 0.3,
                      ),
                    ),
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

/// Auto-playing video with no controls. Tapping the video does nothing.
/// When playback finishes, a small centered replay icon appears.
class ExerciseVideo extends StatefulWidget {
  final String? url;
  final double height;

  const ExerciseVideo({super.key, required this.url, this.height = 200});

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  VideoPlayerController? _vpc;
  bool _initialized = false;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    final url = widget.url;
    if (url == null || url.isEmpty) return;

    _vpc = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize()
          .then((_) {
            if (!mounted) return;
            _vpc!
              ..setLooping(false)
              ..addListener(_onPlaybackTick)
              ..play();
            setState(() => _initialized = true);
          })
          .catchError((_) {
            if (mounted) setState(() => _initialized = false);
          });
  }

  void _onPlaybackTick() {
    final v = _vpc?.value;
    if (v == null || !v.isInitialized || _ended) return;
    if (v.duration > Duration.zero &&
        v.position >= v.duration - const Duration(milliseconds: 250)) {
      setState(() => _ended = true);
    }
  }

  Future<void> _replay() async {
    final vpc = _vpc;
    if (vpc == null || !vpc.value.isInitialized) return;
    await vpc.seekTo(Duration.zero);
    await vpc.play();
    if (mounted) setState(() => _ended = false);
  }

  @override
  void didUpdateWidget(covariant ExerciseVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _vpc?.removeListener(_onPlaybackTick);
      _vpc?.dispose();
      _vpc = null;
      _initialized = false;
      _ended = false;
      _init();
    }
  }

  @override
  void dispose() {
    _vpc?.removeListener(_onPlaybackTick);
    _vpc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (_initialized && _vpc != null)
            IgnorePointer(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _vpc!.value.size.width,
                  height: _vpc!.value.size.height,
                  child: VideoPlayer(_vpc!),
                ),
              ),
            )
          else if (widget.url == null || widget.url!.isEmpty)
            const Center(
              child: Icon(
                Icons.videocam_off_outlined,
                size: 40,
                color: AppColors.primaryMid,
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          if (_ended)
            Center(
              child: Material(
                color: Colors.black.withValues(alpha: 0.5),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _replay,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      Icons.replay_rounded,
                      size: 22,
                      color: Colors.white.withValues(alpha: 0.95),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Auto-playing audio clip. When playback finishes, a replay button appears.
class ExerciseAudio extends StatefulWidget {
  final String? url;
  final double height;

  const ExerciseAudio({super.key, required this.url, this.height = 140});

  @override
  State<ExerciseAudio> createState() => _ExerciseAudioState();
}

class _ExerciseAudioState extends State<ExerciseAudio> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;
  bool _loading = true;
  bool _failed = false;
  bool _ended = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final url = widget.url;
    if (url == null || url.isEmpty) {
      setState(() => _loading = false);
      return;
    }

    _completeSub = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _ended = true;
        _playing = false;
      });
    });

    try {
      await _player.play(UrlSource(url));
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playing = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _replay() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    setState(() {
      _ended = false;
      _playing = true;
      _failed = false;
    });
    try {
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(covariant ExerciseAudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _completeSub?.cancel();
      _player.stop();
      setState(() {
        _loading = true;
        _failed = false;
        _ended = false;
        _playing = false;
      });
      _init();
    }
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primaryMid.withValues(alpha: 0.35)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_loading)
            const CircularProgressIndicator(color: AppColors.primary)
          else if (_failed || widget.url == null || widget.url!.isEmpty)
            const Icon(
              Icons.volume_off_outlined,
              size: 44,
              color: AppColors.primaryMid,
            )
          else ...[
            Icon(
              _playing ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
              size: 56,
              color: AppColors.primary.withValues(alpha: _playing ? 1 : 0.65),
            ),
            if (_playing)
              Positioned(
                bottom: 14,
                child: Text(
                  'Playing…',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
          if (_ended)
            Center(
              child: Material(
                color: Colors.black.withValues(alpha: 0.45),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _replay,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.replay_rounded,
                      size: 24,
                      color: Colors.white.withValues(alpha: 0.95),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A tappable pill used for answer choices and option buttons.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool kurdishLabel;
  final bool selected;
  final bool used;
  final bool animateChanges;
  final ExerciseFeedback? feedback;
  final VoidCallback? onTap;

  const ChoicePill({
    super.key,
    required this.label,
    this.kurdishLabel = false,
    this.selected = false,
    this.used = false,
    this.animateChanges = true,
    this.feedback,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Color border = colors.border;
    Color bg = colors.surface;
    Color fg = colors.textPrimary;
    double borderWidth = 1.5;

    if (feedback == ExerciseFeedback.correct) {
      border = AppColors.easyText;
      bg = AppColors.easy.withValues(alpha: 0.35);
      fg = AppColors.easyText;
      borderWidth = 2.5;
    } else if (feedback == ExerciseFeedback.wrong) {
      border = AppColors.againText;
      bg = AppColors.again.withValues(alpha: 0.35);
      fg = AppColors.againText;
      borderWidth = 2.5;
    } else if (selected) {
      final brightness = Theme.of(context).brightness;
      border = AppColors.primary;
      bg = colors.selectedFill(brightness);
      fg = colors.selectedText(brightness);
      borderWidth = 2;
    }

    // Fade "used" pills by baking alpha into the colors instead of an Opacity
    // layer, which would composite the whole pill subtree offscreen.
    if (used) {
      bg = bg.withValues(alpha: bg.a * 0.35);
      border = border.withValues(alpha: border.a * 0.35);
      fg = fg.withValues(alpha: fg.a * 0.35);
    }

    final shell = Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: used ? null : onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: border, width: borderWidth),
            boxShadow: selected && feedback == null
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 0,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: kurdishLabel
              ? KurdishText(
                  kurdishText: label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: fg,
                    height: 1.25,
                  ),
                )
              : Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: fg,
                    height: 1.25,
                  ),
                ),
        ),
      ),
    );

    if (!animateChanges) return shell;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: shell,
    );
  }
}

/// Full QWERTY keyboard for spell-the-word exercises.
/// Letters in [highlightRemaining] (count > 0) show raised tiles; counts drop as
/// the learner types and rise again on backspace.
class ExerciseSpellingKeyboard extends StatelessWidget {
  static const _rows = [
    ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
    ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
    ['z', 'x', 'c', 'v', 'b', 'n', 'm'],
  ];

  final Map<String, int> highlightRemaining;
  final bool enabled;
  final ValueChanged<String> onLetter;
  final VoidCallback? onBackspace;

  const ExerciseSpellingKeyboard({
    super.key,
    required this.highlightRemaining,
    required this.enabled,
    required this.onLetter,
    this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        const hPad = 6.0;
        const gap = 5.0;
        const backspaceRatio = 1.35;
        final available = constraints.maxWidth - hPad * 2;

        // Size keys so every row fits (including indents + backspace on row 3).
        final row1 = (available - 9 * gap) / 10;
        final row2 = (available - 8 * gap) / 9.45; // 0.45-key indent + 9 keys
        final row3 = (available - 7 * gap) / (7 + backspaceRatio + 0.2);
        final keyWidth = [
          row1,
          row2,
          row3,
        ].reduce((a, b) => a < b ? a : b).clamp(28.0, 52.0);
        final keyHeight = keyWidth * 1.42;
        final fontSize = (keyWidth * 0.58).clamp(15.0, 22.0);
        final backspaceWidth = keyWidth * backspaceRatio;

        Widget buildRow(
          List<String> letters, {
          double indent = 0,
          bool showBackspace = false,
        }) {
          return Padding(
            padding: EdgeInsets.only(left: indent),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < letters.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  _KeyTile(
                    label: letters[i],
                    highlighted: (highlightRemaining[letters[i]] ?? 0) > 0,
                    enabled: enabled,
                    keyWidth: keyWidth,
                    keyHeight: keyHeight,
                    fontSize: fontSize,
                    onTap: () => onLetter(letters[i]),
                  ),
                ],
                if (showBackspace) ...[
                  const SizedBox(width: gap),
                  _BackspaceTile(
                    enabled: enabled && onBackspace != null,
                    width: backspaceWidth,
                    height: keyHeight,
                    onTap: onBackspace,
                  ),
                ],
              ],
            ),
          );
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            hPad,
            10,
            hPad,
            6 + MediaQuery.paddingOf(context).bottom * 0.15,
          ),
          decoration: BoxDecoration(
            color: colors.barBackground,
            border: Border(top: BorderSide(color: colors.barBorder)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildRow(_rows[0]),
              const SizedBox(height: gap + 1),
              buildRow(_rows[1], indent: keyWidth * 0.45),
              const SizedBox(height: gap + 1),
              buildRow(_rows[2], indent: keyWidth * 0.2, showBackspace: true),
            ],
          ),
        );
      },
    );
  }
}

class _KeyTile extends StatelessWidget {
  final String label;
  final bool highlighted;
  final bool enabled;
  final double keyWidth;
  final double keyHeight;
  final double fontSize;
  final VoidCallback onTap;

  const _KeyTile({
    required this.label,
    required this.highlighted,
    required this.enabled,
    required this.keyWidth,
    required this.keyHeight,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        child: SizedBox(
          width: keyWidth,
          height: keyHeight,
          child: highlighted
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 0,
                        offset: const Offset(0, 2),
                      ),
                      BoxShadow(
                        color: colors.primaryLight.withValues(alpha: 0.9),
                        blurRadius: 0,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        height: 1,
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w500,
                      color: colors.textHint,
                      height: 1,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _BackspaceTile extends StatelessWidget {
  final bool enabled;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const _BackspaceTile({
    required this.enabled,
    required this.width,
    required this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        child: Ink(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.backspace_outlined,
            size: height * 0.42,
            color: enabled ? colors.textPrimary : colors.textHint,
          ),
        ),
      ),
    );
  }
}

/// Large green text shown when a word answer is confirmed correct.
class CorrectRevealText extends StatelessWidget {
  final String text;
  const CorrectRevealText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          color: AppColors.easyText,
        ),
      ),
    );
  }
}

/// Prompt shown above an exercise (e.g. "What do you hear?").
class ExercisePrompt extends StatelessWidget {
  final String text;
  const ExercisePrompt(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
