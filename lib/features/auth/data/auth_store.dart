import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthStore {
  AuthStore._();
  static final AuthStore instance = AuthStore._();

  static const _kLoggedIn = 'auth_logged_in';
  static const _kEmail = 'auth_email';
  static const _kPassword = 'auth_password';

  late SharedPreferences _prefs;

  final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(false);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    loggedIn.value = _prefs.getBool(_kLoggedIn) ?? false;
  }

  bool get isLoggedIn => loggedIn.value;

  String? get savedEmail => _prefs.getString(_kEmail);

  /// Démo (TP): on sauvegarde email+password localement
  /// (en vrai: jamais faire ça en prod).
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _prefs.setString(_kEmail, email.trim());
    await _prefs.setString(_kPassword, password);
    await _prefs.setBool(_kLoggedIn, true);
    loggedIn.value = true;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final savedE = _prefs.getString(_kEmail);
    final savedP = _prefs.getString(_kPassword);

    final ok = (savedE == email.trim()) && (savedP == password);
    await _prefs.setBool(_kLoggedIn, ok);
    loggedIn.value = ok;
    return ok;
  }

  Future<void> logout() async {
    await _prefs.setBool(_kLoggedIn, false);
    loggedIn.value = false;
  }

  /// Option: reset complet
  Future<void> clearAll() async {
    await _prefs.remove(_kLoggedIn);
    await _prefs.remove(_kEmail);
    await _prefs.remove(_kPassword);
    loggedIn.value = false;
  }
}