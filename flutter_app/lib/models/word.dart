enum MediaType { video, image, none }

/// Vocabulary entry belonging to a level.
class Word {
  final int id;
  final int levelId;
  final String englishText;
  final String kurdishText;
  final String? phonetic;
  final String? partOfSpeech;
  final String? englishExample;
  final String? kurdishExample;
  final MediaType mediaType;
  final String? videoUrl;
  final String? audioUrl;

  const Word({
    required this.id,
    required this.levelId,
    required this.englishText,
    required this.kurdishText,
    this.phonetic,
    this.partOfSpeech,
    this.englishExample,
    this.kurdishExample,
    this.mediaType = MediaType.none,
    this.videoUrl,
    this.audioUrl,
  });

  /// Unrecognised values (the table also stores `audio`) fall back to
  /// [MediaType.none] rather than throwing, so one odd row cannot fail a level.
  static MediaType _mediaType(Object? raw) {
    switch (raw) {
      case 'video':
        return MediaType.video;
      case 'image':
        return MediaType.image;
      default:
        return MediaType.none;
    }
  }

  factory Word.fromJson(Map<String, dynamic> json) => Word(
        id: (json['id'] as num).toInt(),
        levelId: (json['levelId'] as num).toInt(),
        englishText: json['englishText'] as String,
        kurdishText: json['kurdishText'] as String,
        phonetic: json['phonetic'] as String?,
        partOfSpeech: json['partOfSpeech'] as String?,
        englishExample: json['englishExample'] as String?,
        kurdishExample: json['kurdishExample'] as String?,
        mediaType: _mediaType(json['mediaType']),
        videoUrl: json['videoUrl'] as String?,
        audioUrl: json['audioUrl'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Word && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
