// lib/features/profile/presentation/pages/profile_page.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';

import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/profile/data/profile_store.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileStore.instance.initIfNeeded();

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: ProfileStore.instance.profile,
          builder: (context, profile, _) {
            return ValueListenableBuilder<Uint8List?>(
              valueListenable: ProfileStore.instance.avatarBytes,
              builder: (context, avatar, __) {
                return ValueListenableBuilder<Uint8List?>(
                  valueListenable: ProfileStore.instance.coverBytes,
                  builder: (context, cover, ___) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      children: [
                        _ProfileHeader(
                          name: profile.name,
                          role: profile.role,
                          email: profile.email,
                          initials: profile.initials,
                          avatarBytes: avatar,
                          coverBytes: cover,
                          onBack: () => Navigator.pop(context),
                          onEdit: () => Navigator.pushNamed(
                            context,
                            AppRoutes.editProfile,
                          ),
                        ),
                        const SizedBox(height: 20),

                        _MenuCard(
                          icon: Icons.settings_outlined,
                          title: 'Paramètres',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.settings,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _MenuCard(
                          icon: Icons.shield_outlined,
                          title: 'Confidentialité & Sécurité',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.privacySecurity,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _MenuCard(
                          icon: Icons.notifications_none_outlined,
                          title: 'Notifications',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.notificationsSettings,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _MenuCard(
                          icon: Icons.palette_outlined,
                          title: 'Apparence',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.appearance,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _MenuCard(
                          icon: Icons.help_outline,
                          title: 'Aide',
                          onTap: () =>
                              Navigator.pushNamed(context, AppRoutes.help),
                        ),
                        const SizedBox(height: 12),

                        _MenuCard(
                          icon: Icons.info_outline,
                          title: 'À propos',
                          onTap: () =>
                              Navigator.pushNamed(context, AppRoutes.about),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/* ================= HEADER ================= */

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String role;
  final String email;
  final String initials;
  final Uint8List? avatarBytes;
  final Uint8List? coverBytes;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const _ProfileHeader({
    required this.name,
    required this.role,
    required this.email,
    required this.initials,
    required this.onBack,
    required this.onEdit,
    this.avatarBytes,
    this.coverBytes,
  });

  static const _fallbackCover = 'assets/images/profile_cover.png';
  static const _fallbackAvatar = 'assets/images/profile_avatar.png';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    const coverHeight = 150.0;
    const avatarRadius = 44.0;

    return Container(
      height: coverHeight + avatarRadius + 96,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(.06),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // COVER
          SizedBox(
            height: coverHeight,
            width: double.infinity,
            child: coverBytes != null
                ? Image.memory(coverBytes!, fit: BoxFit.cover)
                : Image.asset(
                    _fallbackCover,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            cs.primary.withOpacity(.22),
                            cs.primary.withOpacity(.08),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),

          // BACK
          Positioned(
            top: 10,
            left: 10,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(.9),
              ),
            ),
          ),

          // AVATAR
          Positioned(
            left: 18,
            top: coverHeight - avatarRadius,
            child: Container(
              width: avatarRadius * 2,
              height: avatarRadius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.surface,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                    color: Colors.black.withOpacity(.1),
                  )
                ],
              ),
              padding: const EdgeInsets.all(4),
              child: ClipOval(
                child: avatarBytes != null
                    ? Image.memory(avatarBytes!, fit: BoxFit.cover)
                    : Image.asset(
                        _fallbackAvatar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          alignment: Alignment.center,
                          color: cs.primary.withOpacity(.12),
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),

          // NAME + INFO
          Positioned(
            left: 18,
            right: 18,
            top: coverHeight + avatarRadius + 10,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        role,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  style: IconButton.styleFrom(
                    backgroundColor: cs.primary.withOpacity(.12),
                    foregroundColor: cs.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ================= MENU CARD ================= */

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return HoverableCard(
      baseColor: Colors.white,
      hoverColor: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(.10),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: cs.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
        ],
      ),
    );
  }
}