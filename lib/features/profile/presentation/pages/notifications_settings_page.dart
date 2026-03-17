import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _SwitchRow(title: 'Annonces', subtitle: 'Être notifié des annonces de cours', defaultValue: true),
          SizedBox(height: 12),
          _SwitchRow(title: 'Questions', subtitle: 'Réponses et mentions', defaultValue: true),
          SizedBox(height: 12),
          _SwitchRow(title: 'Messages privés', subtitle: 'Nouvelle discussion et messages', defaultValue: true),
          SizedBox(height: 12),
          _SwitchRow(title: 'Rappels', subtitle: 'Rappels de rendu / événements', defaultValue: false),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool defaultValue;

  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.defaultValue,
  });

  @override
  State<_SwitchRow> createState() => _SwitchRowState();
}

class _SwitchRowState extends State<_SwitchRow> {
  late bool v;

  @override
  void initState() {
    super.initState();
    v = widget.defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    return HoverableCard(
      baseColor: Colors.white,
      hoverColor: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => setState(() => v = !v),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(widget.subtitle, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Switch(value: v, onChanged: (x) => setState(() => v = x)),
        ],
      ),
    );
  }
}