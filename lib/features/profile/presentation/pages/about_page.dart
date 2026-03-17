import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('À propos', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HoverableCard(
            baseColor: Colors.white,
            hoverColor: const Color(0xFFF8FAFF),
            borderRadius: BorderRadius.circular(18),
            padding: const EdgeInsets.all(16),
            onTap: () {},
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ClassConnect', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                SizedBox(height: 6),
                Text(
                  'Mini réseau social de classe : annonces, questions, posts, messagerie privée.',
                  style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 12),
                Text('Version', style: TextStyle(fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text('0.1.0 (mock)', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}