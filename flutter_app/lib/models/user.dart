/// The signed-in learner.
class User {
  final String id;
  final String name;
  final String email;
  final int xp;
  final int streak;
  final int? currentLevelId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.xp,
    required this.streak,
    this.currentLevelId,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        xp: (json['xp'] as num?)?.toInt() ?? 0,
        streak: (json['streak'] as num?)?.toInt() ?? 0,
        currentLevelId: (json['currentLevelId'] as num?)?.toInt(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          other.id == id &&
          other.name == name &&
          other.email == email &&
          other.xp == xp &&
          other.streak == streak &&
          other.currentLevelId == currentLevelId;

  @override
  int get hashCode =>
      Object.hash(id, name, email, xp, streak, currentLevelId);
}

class AuthResponse {
  final String token;
  final User user;

  const AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        token: json['token'] as String,
        user: User.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
      );
}
