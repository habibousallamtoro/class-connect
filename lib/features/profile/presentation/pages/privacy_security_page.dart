import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class PrivacySecurityPage extends StatelessWidget {
  const PrivacySecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Confidentialité & Sécurité', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _RowItem(
            icon: Icons.lock_outline,
            title: 'Code / Biométrie',
            subtitle: 'Protéger l’accès à l’application',
          ),
          SizedBox(height: 12),
          _RowItem(
            icon: Icons.visibility_off_outlined,
            title: 'Visibilité du profil',
            subtitle: 'Qui peut voir ton email / rôle',
          ),
          SizedBox(height: 12),
          _RowItem(
            icon: Icons.block_outlined,
            title: 'Bloquer un utilisateur',
            subtitle: 'Empêcher les messages privés',
          ),
          SizedBox(height: 12),
          _RowItem(
            icon: Icons.delete_outline,
            title: 'Effacer les données (mock)',
            subtitle: 'Supprime conversations/notifications locales',
            danger: true,
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool danger;

  const _RowItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return HoverableCard(
      baseColor: Colors.white,
      hoverColor: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title (mock)')),
        );
      },
      child: Row(
        children: [
          Icon(icon, color: danger ? const Color(0xFFEF4444) : const Color(0xFF0F172A)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w900, color: danger ? const Color(0xFFEF4444) : null),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
        ],
      ),
    );
  }
}