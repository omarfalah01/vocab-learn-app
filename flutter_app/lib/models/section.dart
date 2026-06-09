import 'package:freezed_annotation/freezed_annotation.dart';

import 'level.dart';

part 'section.freezed.dart';
part 'section.g.dart';

@freezed
class Section with _$Section {
  const factory Section({
    required int id,
    required String slug,
    required String title,
    required int sortOrder,
    required List<Level> levels,
  }) = _Section;

  factory Section.fromJson(Map<String, dynamic> json) => _$SectionFromJson(json);
}
