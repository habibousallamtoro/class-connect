import 'package:flutter/material.dart';
import 'app_strings.dart';

extension TrExtension on BuildContext {
  String tr(String key) {
    final code = Localizations.localeOf(this).languageCode;
    return appStrings[code]?[key] ?? appStrings['fr']?[key] ?? key;
  }
}