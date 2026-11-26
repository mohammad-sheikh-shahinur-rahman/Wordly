import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String name;
  final String email;
  final String institution;
  final String bio;
  final String avatarEmoji;
  final int avatarColorIndex;

  const UserProfile({
    this.name = 'Wordly Academic Scholar',
    this.email = 'scholar@wordly.edu',
    this.institution = 'Cambridge & International Academic System',
    this.bio = 'Dedicated to English Language Mastery, O/A Level & IELTS Target.',
    this.avatarEmoji = '🎓',
    this.avatarColorIndex = 0,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? institution,
    String? bio,
    String? avatarEmoji,
    int? avatarColorIndex,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      institution: institution ?? this.institution,
      bio: bio ?? this.bio,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    );
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier();
});

class UserProfileNotifier extends StateNotifier<UserProfile> {
  static const String _keyName = 'wordly_profile_name';
  static const String _keyEmail = 'wordly_profile_email';
  static const String _keyInstitution = 'wordly_profile_institution';
  static const String _keyBio = 'wordly_profile_bio';
  static const String _keyAvatarEmoji = 'wordly_profile_avatar_emoji';
  static const String _keyAvatarColor = 'wordly_profile_avatar_color';

  UserProfileNotifier() : super(const UserProfile()) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_keyName) ?? 'Wordly Academic Scholar';
      final email = prefs.getString(_keyEmail) ?? 'scholar@wordly.edu';
      final institution = prefs.getString(_keyInstitution) ?? 'Cambridge & International Academic System';
      final bio = prefs.getString(_keyBio) ?? 'Dedicated to English Language Mastery, O/A Level & IELTS Target.';
      final avatarEmoji = prefs.getString(_keyAvatarEmoji) ?? '🎓';
      final avatarColorIndex = prefs.getInt(_keyAvatarColor) ?? 0;

      state = UserProfile(
        name: name,
        email: email,
        institution: institution,
        bio: bio,
        avatarEmoji: avatarEmoji,
        avatarColorIndex: avatarColorIndex,
      );
    } catch (_) {}
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? institution,
    String? bio,
    String? avatarEmoji,
    int? avatarColorIndex,
  }) async {
    final updated = state.copyWith(
      name: name,
      email: email,
      institution: institution,
      bio: bio,
      avatarEmoji: avatarEmoji,
      avatarColorIndex: avatarColorIndex,
    );
    state = updated;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (name != null) await prefs.setString(_keyName, name);
      if (email != null) await prefs.setString(_keyEmail, email);
      if (institution != null) await prefs.setString(_keyInstitution, institution);
      if (bio != null) await prefs.setString(_keyBio, bio);
      if (avatarEmoji != null) await prefs.setString(_keyAvatarEmoji, avatarEmoji);
      if (avatarColorIndex != null) await prefs.setInt(_keyAvatarColor, avatarColorIndex);
    } catch (_) {}
  }
}
