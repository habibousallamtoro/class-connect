import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ValueNotifier<Locale> {
  LocaleController._() : super(const Locale('fr'));

  static final LocaleController instance = LocaleController._();

  static const _prefsKey = 'cc_locale_code';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey) ?? 'fr';
    value = Locale(code);
  }

  Future<void> setLocale(String code) async {
    value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, code);
  }
}