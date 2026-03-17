import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Aide', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Faq(title: 'Comment créer une annonce ?', body: 'Ouvre “Annonces”, puis bouton + pour créer.'),
          SizedBox(height: 12),
          _Faq(title: 'Comment poser une question ?', body: 'Ouvre “Questions”, puis écrire une question.'),
          SizedBox(height: 12),
          _Faq(title: 'Messages privés', body: 'Icône message en haut à droite du feed.'),
          SizedBox(height: 12),
          _Faq(title: 'Problème de synchro ?', body: 'Version mock: pas de backend. Ajoute Firebase plus tard.'),
        ],
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  final String title;
  final String body;

  const _Faq({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return HoverableCard(
      baseColor: Colors.white,
      hoverColor: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}