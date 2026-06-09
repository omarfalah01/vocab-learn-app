import 'package:freezed_annotation/freezed_annotation.dart';

part 'level.freezed.dart';
part 'level.g.dart';

@freezed
class Level with _$Level {
  const factory Level({
    required int id,
    required int sectionId,
    required String code,
    required String name,
    required int sortOrder,
    @Default(0) int stars,
    @JsonKey(name: '_count') LevelCount? count,
  }) = _Level;

  factory Level.fromJson(Map<String, dynamic> json) => _$LevelFromJson(json);
}

@freezed
class LevelCount with _$LevelCount {
  const factory LevelCount({
    @Default(0) int words,
  }) = _LevelCount;

  factory LevelCount.fromJson(Map<String, dynamic> json) => _$LevelCountFromJson(json);
}
