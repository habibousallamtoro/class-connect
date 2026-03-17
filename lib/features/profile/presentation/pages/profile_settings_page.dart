import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/auth/data/session_service.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter'),
        content: const Text(
          'Vous devrez vous reconnecter pour accéder à ClassConnect.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // 1) Nettoyage session (safe)
    try {
      await SessionService().clear();
    } catch (_) {
      // On ne bloque pas la déconnexion sur une prefs cassée.
    }

    // 2) Navigation pro : purge complète de l'historique
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login, // garde exactement la route login de ton projet
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Modifier le profil'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.profileEdit),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Confidentialité'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.profilePrivacy),
          ),

          const Divider(height: 24),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'Compte',
              style: theme.textTheme.titleSmall,
            ),
          ),

          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              'Déconnexion',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _logout(context),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}