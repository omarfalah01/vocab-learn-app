/// A single level inside a Section.
///
/// Plain immutable data class: these models are only ever built from Supabase
/// JSON and read, so they carry a constructor and `fromJson` and nothing else.
class Level {
  final int id;
  final int sectionId;
  final String code;
  final String name;
  final int sortOrder;
  final int stars;
  final LevelCount? count;

  const Level({
    required this.id,
    required this.sectionId,
    required this.code,
    required this.name,
    required this.sortOrder,
    this.stars = 0,
    this.count,
  });

  factory Level.fromJson(Map<String, dynamic> json) => Level(
        id: (json['id'] as num).toInt(),
        sectionId: (json['sectionId'] as num).toInt(),
        code: json['code'] as String,
        name: json['name'] as String,
        sortOrder: (json['sortOrder'] as num).toInt(),
        stars: (json['stars'] as num?)?.toInt() ?? 0,
        count: json['_count'] == null
            ? null
            : LevelCount.fromJson(
                Map<String, dynamic>.from(json['_count'] as Map)),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Level &&
          other.id == id &&
          other.sectionId == sectionId &&
          other.code == code &&
          other.name == name &&
          other.sortOrder == sortOrder &&
          other.stars == stars &&
          other.count == count;

  @override
  int get hashCode =>
      Object.hash(id, sectionId, code, name, sortOrder, stars, count);
}

class LevelCount {
  final int words;

  const LevelCount({this.words = 0});

  factory LevelCount.fromJson(Map<String, dynamic> json) =>
      LevelCount(words: (json['words'] as num?)?.toInt() ?? 0);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LevelCount && other.words == words;

  @override
  int get hashCode => words.hashCode;
}
