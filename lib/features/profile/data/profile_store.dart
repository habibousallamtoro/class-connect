// lib/features/profile/data/profile_store.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:class_connect/features/profile/domain/profile_models.dart';

class ProfileStore {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  static const _kProfileName = 'profile_name';
  static const _kProfileEmail = 'profile_email';
  static const _kProfileRole = 'profile_role';
  static const _kProfileBio = 'profile_bio';
  static const _kProfileInitials = 'profile_initials';

  static const _kAvatarBytes = 'profile_avatar_bytes_base64';
  static const _kCoverBytes = 'profile_cover_bytes_base64';

  SharedPreferences? _prefs;
  bool _initialized = false;

  // Données texte (utilisées par EditProfilePage)
  final ValueNotifier<UserProfile> profile = ValueNotifier<UserProfile>(
    UserProfile(
      id: 'me',
      name: 'Habibou Sall',
      email: 'habibou.sall@psm.fr',
      role: 'Étudiant PSM - M1',
      bio: '',
      initials: 'HS',
    ),
  );

  // Images en mémoire (pour affichage immédiat)
  final ValueNotifier<Uint8List?> avatarBytes = ValueNotifier<Uint8List?>(null);
  final ValueNotifier<Uint8List?> coverBytes = ValueNotifier<Uint8List?>(null);

  /// Appelé depuis main() idéalement (ou au premier écran).
  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();

    // Charger profil texte
    final name = _prefs!.getString(_kProfileName) ?? profile.value.name;
    final email = _prefs!.getString(_kProfileEmail) ?? profile.value.email;
    final role = _prefs!.getString(_kProfileRole) ?? profile.value.role;
    final bio = _prefs!.getString(_kProfileBio) ?? profile.value.bio;
    final initials = _prefs!.getString(_kProfileInitials) ?? _initials(name);

    profile.value = UserProfile(
      id: profile.value.id,
      name: name,
      email: email,
      role: role,
      bio: bio,
      initials: initials,
    );

    // Charger images
    avatarBytes.value = _decode(_prefs!.getString(_kAvatarBytes));
    coverBytes.value = _decode(_prefs!.getString(_kCoverBytes));

    _initialized = true;
  }

  /// Alias si tu l’as déjà appelé ailleurs.
  Future<void> load() => init();

  /// Pour éviter l'await dans initState() si tu veux juste déclencher le load.
  void initIfNeeded() {
    if (_initialized) return;
    // ignore: discarded_futures
    init();
  }

  Future<void> setProfile(UserProfile updated) async {
    await init();
    profile.value = updated;

    await _prefs!.setString(_kProfileName, updated.name);
    await _prefs!.setString(_kProfileEmail, updated.email);
    await _prefs!.setString(_kProfileRole, updated.role);
    await _prefs!.setString(_kProfileBio, updated.bio);
    await _prefs!.setString(_kProfileInitials, updated.initials);
  }

  Future<void> setAvatarBytes(Uint8List bytes) async {
    await init();
    avatarBytes.value = bytes;
    await _prefs!.setString(_kAvatarBytes, base64Encode(bytes));
  }

  Future<void> setCoverBytes(Uint8List bytes) async {
    await init();
    coverBytes.value = bytes;
    await _prefs!.setString(_kCoverBytes, base64Encode(bytes));
  }

  Future<void> clearAvatar() async {
    await init();
    avatarBytes.value = null;
    await _prefs!.remove(_kAvatarBytes);
  }

  Future<void> clearCover() async {
    await init();
    coverBytes.value = null;
    await _prefs!.remove(_kCoverBytes);
  }

  static Uint8List? _decode(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try {
      return base64Decode(b64);
    } catch (_) {
      return null;
    }
  }

  static String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    final first = parts.first[0].toUpperCase();
    final last = parts.length > 1 ? parts.last[0].toUpperCase() : '';
    return (first + last).trim();
  }
}