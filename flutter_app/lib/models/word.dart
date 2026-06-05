import 'package:freezed_annotation/freezed_annotation.dart';

part 'word.freezed.dart';
part 'word.g.dart';

enum MediaType { video, image, none }

@freezed
class Word with _$Word {
  const factory Word({
    required int id,
    required int levelId,
    required String englishText,
    required String kurdishText,
    String? phonetic,
    String? partOfSpeech,
    String? englishExample,
    String? kurdishExample,
    @Default(MediaType.none) MediaType mediaType,
    String? videoUrl,
    String? audioUrl,
  }) = _Word;

  factory Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);
}
