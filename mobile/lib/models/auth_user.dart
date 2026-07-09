class Bmi {
  final double value;
  final String category;
  Bmi({required this.value, required this.category});

  factory Bmi.fromJson(Map<String, dynamic> json) => Bmi(
        value: (json['value'] as num).toDouble(),
        category: json['category'] as String,
      );
}

class AuthUser {
  final String id;
  final String username;
  final String email;
  final String provider;
  final String? avatarUrl;
  final double? heightCm;
  final double? weightKg;
  final int? age;
  final bool onboardingCompleted;
  final Bmi? bmi;

  AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.provider,
    this.avatarUrl,
    this.heightCm,
    this.weightKg,
    this.age,
    this.onboardingCompleted = false,
    this.bmi,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      provider: json['provider'] as String? ?? 'local',
      avatarUrl: json['avatarUrl'] as String?,
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      age: json['age'] as int?,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      bmi: json['bmi'] != null
          ? Bmi.fromJson(json['bmi'] as Map<String, dynamic>)
          : null,
    );
  }
}
