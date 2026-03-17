// lib/features/notifications/domain/notification_item.dart

enum NotifType {
  like,
  comment,
  follow,
  mention,
  reply,
  newPost,
  announcement,
}

class NotificationItem {
  final String id;
  final NotifType type;

  final String actorName;
  final String actorInitials;

  final String title;
  final String subtitle;
  final DateTime createdAt;

  final bool isRead;

  final String? targetId;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.actorName,
    required this.actorInitials,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.isRead = false,
    this.targetId,
  });

  NotificationItem copyWith({
    String? id,
    NotifType? type,
    String? actorName,
    String? actorInitials,
    String? title,
    String? subtitle,
    DateTime? createdAt,
    bool? isRead,
    String? targetId,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      actorName: actorName ?? this.actorName,
      actorInitials: actorInitials ?? this.actorInitials,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      targetId: targetId ?? this.targetId,
    );
  }
}