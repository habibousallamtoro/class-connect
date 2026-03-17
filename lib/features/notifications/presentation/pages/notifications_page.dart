// lib/features/notifications/presentation/pages/notifications_page.dart

import 'package:flutter/material.dart';
import 'package:class_connect/features/notifications/data/notifications_store.dart';
import 'package:class_connect/features/notifications/domain/notification_item.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Tout marquer comme lu',
            onPressed: () => NotificationsStore.instance.markAllRead(),
            icon: const Icon(Icons.done_all),
          ),
          PopupMenuButton<_NotifMenu>(
            tooltip: 'Plus',
            onSelected: (a) {
              if (a == _NotifMenu.clear) NotificationsStore.instance.clear();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _NotifMenu.clear,
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18),
                    SizedBox(width: 10),
                    Text('Vider'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: cs.primary,
          indicatorWeight: 3,
          labelColor: Colors.black,
          unselectedLabelColor: const Color(0xFF64748B),
          tabs: const [
            Tab(text: 'Tout'),
            Tab(text: 'Mentions'),
            Tab(text: 'Social'),
          ],
        ),
      ),
      body: ValueListenableBuilder<List<NotificationItem>>(
        valueListenable: NotificationsStore.instance.items,
        builder: (context, all, _) {
          final sorted = List<NotificationItem>.from(all)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          final mentions = sorted
              .where((n) => n.type == NotifType.mention || n.type == NotifType.reply)
              .toList();

          final social = sorted
              .where((n) => n.type == NotifType.like || n.type == NotifType.comment || n.type == NotifType.follow)
              .toList();

          return TabBarView(
            controller: _tabs,
            children: [
              _NotifList(items: sorted),
              _NotifList(items: mentions),
              _NotifList(items: social),
            ],
          );
        },
      ),
    );
  }
}

enum _NotifMenu { clear }

class _NotifList extends StatelessWidget {
  final List<NotificationItem> items;
  const _NotifList({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Center(child: Text('Aucune notification.'));

    final groups = _groupByLabel(items);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      children: [
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 8),
            child: Text(
              g.label,
              style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
          ),
          for (final n in g.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NotifTile(item: n),
            ),
        ]
      ],
    );
  }
}

class _NotifTile extends StatelessWidget {
  final NotificationItem item;
  const _NotifTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final bg = item.isRead ? Colors.white : const Color(0xFFF8FAFF);

    return HoverableCard(
      baseColor: bg,
      hoverColor: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onTap: () => NotificationsStore.instance.toggleRead(item.id),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(initials: item.actorInitials),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w900,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _timeLabel(item.createdAt),
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _TypePill(type: item.type),
                    const Spacer(),
                    _ActionButton(item: item),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final NotificationItem item;
  const _ActionButton({required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.type == NotifType.follow) {
      return OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Suivre', style: TextStyle(fontWeight: FontWeight.w900)),
      );
    }

    return FilledButton(
      onPressed: () {},
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Text('Voir', style: TextStyle(fontWeight: FontWeight.w900)),
    );
  }
}

class _TypePill extends StatelessWidget {
  final NotifType type;
  const _TypePill({required this.type});

  @override
  Widget build(BuildContext context) {
    final mapped = _map(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(mapped.icon, size: 16, color: const Color(0xFF0F172A)),
          const SizedBox(width: 6),
          Text(mapped.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }

  _TypeMap _map(NotifType t) {
    switch (t) {
      case NotifType.like:
        return const _TypeMap(Icons.favorite, 'Like');
      case NotifType.comment:
        return const _TypeMap(Icons.chat_bubble_outline, 'Commentaire');
      case NotifType.follow:
        return const _TypeMap(Icons.person_add_alt_1, 'Follow');
      case NotifType.mention:
        return const _TypeMap(Icons.alternate_email, 'Mention');
      case NotifType.reply:
        return const _TypeMap(Icons.reply, 'Réponse');
      case NotifType.newPost:
        return const _TypeMap(Icons.photo_library_outlined, 'Post');
      case NotifType.announcement:
        return const _TypeMap(Icons.campaign_outlined, 'Annonce');
    }
  }
}

class _TypeMap {
  final IconData icon;
  final String label;
  const _TypeMap(this.icon, this.label);
}

class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
      ),
    );
  }
}

/* ---------- helpers ---------- */

String _timeLabel(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return 'à l’instant';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  return '${diff.inDays} j';
}

class _Group {
  final String label;
  final List<NotificationItem> items;
  _Group(this.label, this.items);
}

List<_Group> _groupByLabel(List<NotificationItem> items) {
  final now = DateTime.now();

  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  final today = <NotificationItem>[];
  final yesterday = <NotificationItem>[];
  final week = <NotificationItem>[];
  final older = <NotificationItem>[];

  for (final n in items) {
    if (sameDay(n.createdAt, now)) {
      today.add(n);
      continue;
    }
    final y = now.subtract(const Duration(days: 1));
    if (sameDay(n.createdAt, y)) {
      yesterday.add(n);
      continue;
    }
    if (now.difference(n.createdAt).inDays < 7) {
      week.add(n);
      continue;
    }
    older.add(n);
  }

  final out = <_Group>[];
  if (today.isNotEmpty) out.add(_Group('Aujourd’hui', today));
  if (yesterday.isNotEmpty) out.add(_Group('Hier', yesterday));
  if (week.isNotEmpty) out.add(_Group('Cette semaine', week));
  if (older.isNotEmpty) out.add(_Group('Plus ancien', older));
  return out;
}