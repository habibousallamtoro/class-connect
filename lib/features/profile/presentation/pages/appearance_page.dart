import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';
import 'package:class_connect/app/theme/theme_controller.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        title: const Text('Apparence', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeController.instance,
        builder: (context, mode, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HoverableCard(
                baseColor: cs.surfaceContainerHighest,
                hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                onTap: () {},
                child: Text(
                  'Choisis comment ClassConnect affiche le thème.\n'
                  'Le mode “Système” suit le thème du téléphone.',
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _RadioTile(
                title: 'Système',
                value: ThemeMode.system,
                groupValue: mode,
                onChanged: ThemeController.instance.setMode,
              ),
              const SizedBox(height: 10),
              _RadioTile(
                title: 'Clair',
                value: ThemeMode.light,
                groupValue: mode,
                onChanged: ThemeController.instance.setMode,
              ),
              const SizedBox(height: 10),
              _RadioTile(
                title: 'Sombre',
                value: ThemeMode.dark,
                groupValue: mode,
                onChanged: ThemeController.instance.setMode,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final String title;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;

  const _RadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = value == groupValue;

    return HoverableCard(
      baseColor: cs.surfaceContainerHighest,
      hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      onTap: () => onChanged(value),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: selected ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
          Radio<ThemeMode>(
            value: value,
            groupValue: groupValue,
            onChanged: (v) => onChanged(v ?? value),
          ),
        ],
      ),
    );
  }
}