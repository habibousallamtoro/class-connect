import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalUser {
  final String fullName;
  final String emailOrPhone;
  final String password;

  const LocalUser({
    required this.fullName,
    required this.emailOrPhone,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'emailOrPhone': emailOrPhone,
        'password': password,
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        fullName: (json['fullName'] ?? '') as String,
        emailOrPhone: (json['emailOrPhone'] ?? '') as String,
        password: (json['password'] ?? '') as String,
      );
}

class AuthLocalService {
  static const _kUser = 'cc_user';
  static const _kSession = 'cc_session_email';

  Future<void> saveUser(LocalUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<LocalUser?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    return LocalUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setLoggedIn(String emailOrPhone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, emailOrPhone);
  }

  Future<String?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kSession);
    if (s == null || s.isEmpty) return null;
    return s;
  }

  Future<bool> isLoggedIn() async => (await getSession()) != null;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
    await prefs.remove(_kUser);
  }

  Future<bool> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final user = await getUser();
    if (user == null) return false;

    final ok = user.emailOrPhone.trim() == emailOrPhone.trim() && user.password == password;
    if (ok) {
      await setLoggedIn(user.emailOrPhone);
    }
    return ok;
  }

  Future<void> register({
    required String fullName,
    required String emailOrPhone,
    required String password,
  }) async {
    final user = LocalUser(
      fullName: fullName.trim(),
      emailOrPhone: emailOrPhone.trim(),
      password: password,
    );
    await saveUser(user);
    await setLoggedIn(user.emailOrPhone);
  }
}