import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

import '../../models/word.dart';
import '../../models/progress.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/kurdish_text.dart';

class LessonScreen extends ConsumerWidget {
  final int levelId;
  const LessonScreen({super.key, required this.levelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(lessonSessionProvider(levelId));

    return sessionAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (currentWord) {
        if (currentWord == null) {
          final notifier = ref.read(lessonSessionProvider(levelId).notifier);
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final result = notifier.result(levelId);
            try {
              await ref.read(apiClientProvider).completeLevel(
                    levelId: levelId,
                    xpEarned: result.xpEarned,
                  );
            } catch (_) {}
            await ref.read(authStateProvider.notifier).refreshUser();
            if (context.mounted) {
              context.go('/lesson/complete', extra: result);
            }
          });
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final notifier = ref.read(lessonSessionProvider(levelId).notifier);

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentWidth),
                child: Column(
                  children: [
                    // ── Top bar ─────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(context.hPadding, 12, context.hPadding, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Icon(Icons.close, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _ProgressDots(current: notifier.currentIndex, total: notifier.total)),
                          const SizedBox(width: 12),
                          Text(
                            '${notifier.currentIndex + 1} of ${notifier.total}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),

                    // ── Word label ───────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(context.hPadding, 8, context.hPadding, 0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Word ${notifier.currentIndex + 1} of ${notifier.total}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: context.hPadding, vertical: 12),
                        child: _WordCardView(word: currentWord),
                      ),
                    ),

                    // ── Continue button ──────────────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(context.hPadding, 8, context.hPadding, 20),
                      child: FilledButton(
                        onPressed: () => notifier.markKnown(true),
                        child: const Text('Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Progress dots ─────────────────────────────────────────────────────────────

class _ProgressDots extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : current / total,
        minHeight: 6,
        backgroundColor: AppColors.border,
        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
      ),
    );
  }
}

// ── Word card view ────────────────────────────────────────────────────────────

class _WordCardView extends StatefulWidget {
  final Word word;
  const _WordCardView({required this.word});

  @override
  State<_WordCardView> createState() => _WordCardViewState();
}

class _WordCardViewState extends State<_WordCardView> {
  VideoPlayerController? _vpc;
  ChewieController? _chewie;
  final _audio = AudioPlayer();

  @override
  void initState() {
    super.initState();
    if (widget.word.mediaType == MediaType.video && widget.word.videoUrl != null) {
      _vpc = VideoPlayerController.networkUrl(Uri.parse(widget.word.videoUrl!))
        ..initialize().then((_) {
          _chewie = ChewieController(
            videoPlayerController: _vpc!,
            autoPlay: false,
            looping: false,
            aspectRatio: 16 / 9,
            materialProgressColors: ChewieProgressColors(
              playedColor: AppColors.primary,
              handleColor: AppColors.primary,
              backgroundColor: AppColors.border,
              bufferedColor: AppColors.primaryMid,
            ),
          );
          if (mounted) setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _vpc?.dispose();
    _chewie?.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Media area
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          clipBehavior: Clip.antiAlias,
          child: _chewie != null
              ? Chewie(controller: _chewie!)
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.image_outlined, size: 48, color: AppColors.primaryMid),
                    if (word.videoUrl != null)
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: const Text('0:04', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 20),

        // English word + audio
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                word.englishText,
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            if (word.audioUrl != null)
              IconButton(
                icon: const Icon(Icons.volume_up_outlined, color: AppColors.textSecondary),
                onPressed: () => _audio.play(UrlSource(word.audioUrl!)),
              ),
          ],
        ),

        // Kurdish translation
        KurdishText(kurdishText: word.kurdishText, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),

        // Phonetic · part of speech
        if (word.phonetic != null || word.partOfSpeech != null)
          Text(
            [word.phonetic, word.partOfSpeech].where((s) => s != null).join(' · '),
            style: Theme.of(context).textTheme.bodyMedium,
          ),

        // Example
        if (word.englishExample != null) ...[
          const SizedBox(height: 20),
          _ExampleBlock(english: word.englishExample!, kurdish: word.kurdishExample, highlight: word.englishText),
        ],
      ],
    );
  }
}

// ── Example sentence block ────────────────────────────────────────────────────

class _ExampleBlock extends StatelessWidget {
  final String english;
  final String? kurdish;
  final String highlight;

  const _ExampleBlock({required this.english, this.kurdish, required this.highlight});

  @override
  Widget build(BuildContext context) {
    // Build rich text with highlighted word
    final lc = english.toLowerCase();
    final idx = lc.indexOf(highlight.toLowerCase());

    Widget englishWidget;
    if (idx >= 0) {
      englishWidget = RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyLarge,
          children: [
            TextSpan(text: english.substring(0, idx)),
            TextSpan(
              text: english.substring(idx, idx + highlight.length),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
            TextSpan(text: english.substring(idx + highlight.length)),
          ],
        ),
      );
    } else {
      englishWidget = Text(english, style: Theme.of(context).textTheme.bodyLarge);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        englishWidget,
        if (kurdish != null) ...[
          const SizedBox(height: 4),
          KurdishText(kurdishText: kurdish!, style: Theme.of(context).textTheme.bodyMedium, isExample: true),
        ],
      ],
    );
  }
}
