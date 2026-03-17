import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final String bio;
  final String initials;

  final bool isDarkMode;
  final bool notificationsEnabled;
  final bool privateAccount;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.bio,
    required this.initials,
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.privateAccount = false,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? role,
    String? bio,
    bool? isDarkMode,
    bool? notificationsEnabled,
    bool? privateAccount,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      initials: initials,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      privateAccount: privateAccount ?? this.privateAccount,
    );
  }
}