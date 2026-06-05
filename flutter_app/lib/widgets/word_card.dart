import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

import '../models/word.dart';
import 'kurdish_text.dart';

class WordCard extends StatefulWidget {
  final Word word;
  const WordCard({super.key, required this.word});

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  VideoPlayerController? _vpController;
  ChewieController? _chewieController;
  final _audio = AudioPlayer();
  bool _videoLoaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.word.mediaType == MediaType.video && widget.word.videoUrl != null) {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    _vpController = VideoPlayerController.networkUrl(Uri.parse(widget.word.videoUrl!));
    await _vpController!.initialize();
    _chewieController = ChewieController(
      videoPlayerController: _vpController!,
      autoPlay: false,
      looping: false,
      aspectRatio: 16 / 9,
    );
    if (mounted) setState(() => _videoLoaded = true);
  }

  Future<void> _playAudio() async {
    if (widget.word.audioUrl != null) {
      await _audio.play(UrlSource(widget.word.audioUrl!));
    }
  }

  @override
  void dispose() {
    _vpController?.dispose();
    _chewieController?.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Part of speech badge
            if (word.partOfSpeech != null)
              Chip(label: Text(word.partOfSpeech!), side: BorderSide.none, backgroundColor: theme.colorScheme.secondaryContainer),
            const SizedBox(height: 16),

            // English + Kurdish bilingual word display
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(word.englishText, style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      if (word.phonetic != null)
                        Text(word.phonetic!, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      KurdishText(kurdishText: word.kurdishText, style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                if (word.audioUrl != null)
                  IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: _playAudio,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),

            // Video player
            if (word.mediaType == MediaType.video && _videoLoaded && _chewieController != null) ...[
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(aspectRatio: 16 / 9, child: Chewie(controller: _chewieController!)),
              ),
            ],

            // Example sentences
            if (word.englishExample != null || word.kurdishExample != null) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (word.englishExample != null)
                      Text('"${word.englishExample}"',
                          style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
                    if (word.kurdishExample != null) ...[
                      const SizedBox(height: 6),
                      KurdishText(
                        kurdishText: '"${word.kurdishExample}"',
                        style: theme.textTheme.bodyMedium,
                        isExample: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
