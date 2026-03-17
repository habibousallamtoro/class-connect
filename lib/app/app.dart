import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/app/theme/theme_controller.dart';
import 'package:class_connect/core/l10n/locale_controller.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, mode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: LocaleController.instance,
          builder: (context, locale, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'ClassConnect',
              themeMode: mode,
              locale: locale,

              supportedLocales: const [
                Locale('fr'),
                Locale('en'),
                Locale('ar'),
              ],

              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],

              theme: ThemeData(
                useMaterial3: true,
                colorSchemeSeed: const Color(0xFF2563EB),
                brightness: Brightness.light,
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorSchemeSeed: const Color(0xFF2563EB),
                brightness: Brightness.dark,
              ),
              routes: AppRoutes.routes,
              onGenerateRoute: AppRoutes.onGenerateRoute,
              initialRoute: AppRoutes.splash,
            );
          },
        );
      },
    );
  }
}