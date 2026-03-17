import 'package:flutter/material.dart';
import 'package:class_connect/core/l10n/locale_controller.dart';
import 'package:class_connect/core/l10n/tr.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(
          context.tr('language'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.instance,
        builder: (context, locale, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _LanguageTile(
                title: 'Français',
                code: 'fr',
                selected: locale.languageCode == 'fr',
              ),
              const SizedBox(height: 12),
              _LanguageTile(
                title: 'English',
                code: 'en',
                selected: locale.languageCode == 'en',
              ),
              const SizedBox(height: 12),
              _LanguageTile(
                title: 'العربية',
                code: 'ar',
                selected: locale.languageCode == 'ar',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String title;
  final String code;
  final bool selected;

  const _LanguageTile({
    required this.title,
    required this.code,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return HoverableCard(
      baseColor: cs.surfaceContainerHighest,
      hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => LocaleController.instance.setLocale(code),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          if (selected)
            Icon(Icons.check_circle, color: cs.primary)
          else
            Icon(Icons.circle_outlined, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}