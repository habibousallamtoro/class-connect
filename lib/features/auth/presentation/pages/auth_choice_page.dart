import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';

/// Page conservée uniquement pour compatibilité si tu as encore des liens
/// vers /auth-choice. Elle redirige immédiatement vers la page Connexion.
/// Tu peux la supprimer plus tard quand tout pointe vers AppRoutes.login.
class AuthChoicePage extends StatefulWidget {
  const AuthChoicePage({super.key});

  @override
  State<AuthChoicePage> createState() => _AuthChoicePageState();
}

class _AuthChoicePageState extends State<AuthChoicePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}