import 'level.dart';

/// A course section holding an ordered list of [Level]s.
class Section {
  final int id;
  final String slug;
  final String title;
  final int sortOrder;
  final List<Level> levels;

  const Section({
    required this.id,
    required this.slug,
    required this.title,
    required this.sortOrder,
    required this.levels,
  });

  factory Section.fromJson(Map<String, dynamic> json) => Section(
        id: (json['id'] as num).toInt(),
        slug: json['slug'] as String,
        title: json['title'] as String,
        sortOrder: (json['sortOrder'] as num).toInt(),
        levels: (json['levels'] as List<dynamic>? ?? const [])
            .map((e) => Level.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(growable: false),
      );
}
