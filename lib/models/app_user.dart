// App user model for Firestore / auth
// =============================================================================

class AppUser {
  final String id;
  final String email;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String bio;

  const AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'usernameLower': username.toLowerCase(),
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'bio': bio,
    };
  }

  static AppUser? fromMap(String id, Map<String, dynamic>? data) {
    if (data == null) return null;
    return AppUser(
      id: id,
      email: data['email'] as String? ?? '',
      username: data['username'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      avatarUrl: data['avatarUrl'] as String?,
      bio: data['bio'] as String? ?? '',
    );
  }

  AppUser copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
  }) {
    return AppUser(
      id: id,
      email: email,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
    );
  }
}
