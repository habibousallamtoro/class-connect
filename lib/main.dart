import 'package:flutter/material.dart';
import 'package:class_connect/app/app.dart';
import 'package:class_connect/app/theme/theme_controller.dart';
import 'package:class_connect/core/l10n/locale_controller.dart';
import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/profile/data/profile_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeController.instance.init();
  await LocaleController.instance.init();
  await FeedStore.instance.init();
  await ProfileStore.instance.init();

  runApp(const App());
}