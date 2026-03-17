import 'package:flutter/material.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';
import 'package:class_connect/features/auth/data/session_service.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/core/l10n/tr.dart';
import 'package:class_connect/core/l10n/locale_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('logout')),
        content: Text(context.tr('logout_redirect')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('logout')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await SessionService().clear();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  String _currentLanguageLabel(BuildContext context) {
    switch (LocaleController.instance.value.languageCode) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      case 'fr':
      default:
        return 'Français';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(
          context.tr('settings'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.instance,
        builder: (context, locale, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HoverableCard(
                baseColor: cs.surfaceContainerHighest,
                hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.all(16),
                onTap: () {},
                child: Row(
                  children: [
                    Icon(Icons.school_outlined, color: cs.onSurface),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('class_training'),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              HoverableCard(
                baseColor: cs.surfaceContainerHighest,
                hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.all(16),
                onTap: () => Navigator.pushNamed(context, AppRoutes.language),
                child: Row(
                  children: [
                    Icon(Icons.language_outlined, color: cs.onSurface),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('language'),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      _currentLanguageLabel(context),
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              HoverableCard(
                baseColor: cs.surfaceContainerHighest,
                hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.all(16),
                onTap: () => Navigator.pushNamed(context, AppRoutes.resources),
                child: Row(
                  children: [
                    Icon(Icons.folder_copy_outlined, color: cs.onSurface),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('resources_documents'),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              _SwitchCard(
                icon: Icons.lock_outline,
                title: context.tr('lock'),
                subtitle: context.tr('lock_subtitle'),
              ),

              const SizedBox(height: 12),

              _SwitchCard(
                icon: Icons.cloud_outlined,
                title: context.tr('local_backup'),
                subtitle: context.tr('local_backup_subtitle'),
                defaultValue: true,
              ),

              const SizedBox(height: 18),

              Text(
                context.tr('account'),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: cs.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 10),

              HoverableCard(
                baseColor: cs.surfaceContainerHighest,
                hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                onTap: () => _logout(context),
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Color(0xFFEF4444)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('logout'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SwitchCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool defaultValue;

  const _SwitchCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.defaultValue = false,
  });

  @override
  State<_SwitchCard> createState() => _SwitchCardState();
}

class _SwitchCardState extends State<_SwitchCard> {
  late bool v;

  @override
  void initState() {
    super.initState();
    v = widget.defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return HoverableCard(
      baseColor: cs.surfaceContainerHighest,
      hoverColor: cs.surfaceContainerHighest.withOpacity(.9),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => setState(() => v = !v),
      child: Row(
        children: [
          Icon(widget.icon, color: cs.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: v,
            onChanged: (x) => setState(() => v = x),
          ),
        ],
      ),
    );
  }
}