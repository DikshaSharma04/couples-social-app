class CoupleProfile {
  final String id;
  final String names;
  final String displayName;
  final List<String> profilePhotos;
  final List<String> hobbies;
  final List<String> languages;
  final String bio;
  final bool verified;
  final DateTime createdAt;
  final Map<String, dynamic> privacySettings;
  final Map<String, dynamic> icebreakerAnswers;

  CoupleProfile({
    required this.id,
    required this.names,
    required this.displayName,
    required this.profilePhotos,
    required this.hobbies,
    required this.languages,
    required this.bio,
    required this.verified,
    required this.createdAt,
    required this.privacySettings,
    required this.icebreakerAnswers,
  });

  factory CoupleProfile.fromJson(Map<String, dynamic> json) {
    return CoupleProfile(
      id: json['id'],
      names: json['names'],
      displayName: json['display_name'],
      profilePhotos: List<String>.from(json['profile_photos'] ?? []),
      hobbies: List<String>.from(json['hobbies'] ?? []),
      languages: List<String>.from(json['languages'] ?? []),
      bio: json['bio'] ?? '',
      verified: json['verified'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      privacySettings: json['privacy_settings'] ?? {},
      icebreakerAnswers: json['icebreaker_answers'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'names': names,
      'display_name': displayName,
      'profile_photos': profilePhotos,
      'hobbies': hobbies,
      'languages': languages,
      'bio': bio,
      'verified': verified,
      'created_at': createdAt.toIso8601String(),
      'privacy_settings': privacySettings,
      'icebreaker_answers': icebreakerAnswers,
    };
  }
}