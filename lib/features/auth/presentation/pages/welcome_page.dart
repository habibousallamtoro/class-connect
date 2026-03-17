import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;
            final illustrationMaxH = (h * 0.48).clamp(240.0, 420.0);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      SizedBox(
                        height: illustrationMaxH,
                        child: Image.asset(
                          'assets/images/welcome_illustration.png',
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 26),

                      Image.asset(
                        'assets/images/classconnect_wordmark.png',
                        width: 360,
                        fit: BoxFit.contain,
                      ),

                      const Spacer(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.onboarding2, // 👈 ICI MODIFIÉ
                              );
                            },
                            child: const Text(
                              'Suivant',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),
                      const _PagerDots(count: 4, activeIndex: 0),
                      const SizedBox(height: 22),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PagerDots extends StatelessWidget {
  final int count;
  final int activeIndex;

  const _PagerDots({
    required this.count,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF2563EB)
                : const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}