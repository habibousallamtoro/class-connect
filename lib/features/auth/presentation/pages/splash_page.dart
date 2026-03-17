import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/auth/data/auth_local_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final _auth = AuthLocalService();

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 400), () async {
      if (!mounted) return;

      final logged = await _auth.isLoggedIn();

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        logged ? AppRoutes.home : AppRoutes.welcome,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'ClassConnect',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}