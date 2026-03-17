// lib/features/notifications/data/mock_notifications.dart

import 'package:class_connect/features/notifications/domain/notification_item.dart';

String _id(String p, int i) => '$p-$i-${DateTime.now().millisecondsSinceEpoch}';

final List<NotificationItem> mockNotifications = [
  NotificationItem(
    id: _id('n', 1),
    type: NotifType.like,
    actorName: 'Awa Diop',
    actorInitials: 'AD',
    title: 'Awa Diop a aimé votre post',
    subtitle: '“Nouvelle feature live sur ClassConnect…”',
    createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
    isRead: false,
  ),
  NotificationItem(
    id: _id('n', 2),
    type: NotifType.comment,
    actorName: 'Moussa Ba',
    actorInitials: 'MB',
    title: 'Moussa Ba a commenté votre annonce',
    subtitle: '“OK pour B204, merci !”',
    createdAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 10)),
    isRead: false,
  ),
  NotificationItem(
    id: _id('n', 3),
    type: NotifType.follow,
    actorName: 'Fatou Ndiaye',
    actorInitials: 'FN',
    title: 'Fatou Ndiaye vous suit',
    subtitle: 'Nouveau follower',
    createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    isRead: true,
  ),
  NotificationItem(
    id: _id('n', 4),
    type: NotifType.mention,
    actorName: 'Délégué de classe',
    actorInitials: 'DC',
    title: 'Vous avez été mentionné(e)',
    subtitle: '“@Habibou Sall peux-tu vérifier le drive ?”',
    createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    isRead: true,
  ),
  NotificationItem(
    id: _id('n', 5),
    type: NotifType.reply,
    actorName: 'Administration',
    actorInitials: 'AD',
    title: 'Réponse à votre question',
    subtitle: '“On fera la migration via versionning…”',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    isRead: true,
  ),
];