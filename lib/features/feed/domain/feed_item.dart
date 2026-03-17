import 'dart:convert';
import 'dart:typed_data';

enum FeedKind { chat, annonce, question, post }

class FeedComment {
  final String id;
  final String authorName;
  final String authorInitials;
  final String text;
  final DateTime createdAt;

  const FeedComment({
    required this.id,
    required this.authorName,
    required this.authorInitials,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'authorInitials': authorInitials,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  static FeedComment fromJson(Map<String, dynamic> j) => FeedComment(
        id: (j['id'] ?? '') as String,
        authorName: (j['authorName'] ?? '') as String,
        authorInitials: (j['authorInitials'] ?? '') as String,
        text: (j['text'] ?? '') as String,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class FeedItem {
  final String id;
  final FeedKind kind;

  final String authorName;
  final String authorInitials;

  final String title;
  final String body;

  final DateTime createdAt;

  final int likes;
  final bool likedByMe;

  final List<FeedComment> comments;

  final bool isDeleted;

  /// Posts: soit asset, soit bytes (upload local)
  final String? imageAsset;
  final Uint8List? imageBytes;

  const FeedItem({
    required this.id,
    required this.kind,
    required this.authorName,
    required this.authorInitials,
    required this.title,
    required this.body,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
    this.comments = const [],
    this.isDeleted = false,
    this.imageAsset,
    this.imageBytes,
  });

  int get commentsCount => comments.length;

  FeedItem copyWith({
    String? id,
    FeedKind? kind,
    String? authorName,
    String? authorInitials,
    String? title,
    String? body,
    DateTime? createdAt,
    int? likes,
    bool? likedByMe,
    List<FeedComment>? comments,
    bool? isDeleted,
    String? imageAsset,
    Uint8List? imageBytes,
    bool clearImageBytes = false,
    bool clearImageAsset = false,
  }) {
    return FeedItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      authorName: authorName ?? this.authorName,
      authorInitials: authorInitials ?? this.authorInitials,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      likedByMe: likedByMe ?? this.likedByMe,
      comments: comments ?? this.comments,
      isDeleted: isDeleted ?? this.isDeleted,
      imageAsset: clearImageAsset ? null : (imageAsset ?? this.imageAsset),
      imageBytes: clearImageBytes ? null : (imageBytes ?? this.imageBytes),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'authorName': authorName,
        'authorInitials': authorInitials,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'likes': likes,
        'likedByMe': likedByMe,
        'comments': comments.map((c) => c.toJson()).toList(),
        'isDeleted': isDeleted,
        'imageAsset': imageAsset,
        'imageBytesB64': imageBytes == null ? null : base64Encode(imageBytes!),
      };

  static FeedItem fromJson(Map<String, dynamic> j) {
    final kindStr = (j['kind'] ?? 'chat') as String;
    final kind = FeedKind.values.where((e) => e.name == kindStr).firstOrNull ?? FeedKind.chat;

    final commentsJson = (j['comments'] as List?) ?? const [];
    final comments = commentsJson
        .whereType<Map>()
        .map((m) => FeedComment.fromJson(m.cast<String, dynamic>()))
        .toList();

    final b64 = j['imageBytesB64'] as String?;
    Uint8List? bytes;
    if (b64 != null && b64.isNotEmpty) {
      try {
        bytes = base64Decode(b64);
      } catch (_) {
        bytes = null;
      }
    }

    return FeedItem(
      id: (j['id'] ?? '') as String,
      kind: kind,
      authorName: (j['authorName'] ?? '') as String,
      authorInitials: (j['authorInitials'] ?? '') as String,
      title: (j['title'] ?? '') as String,
      body: (j['body'] ?? '') as String,
      createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      likes: (j['likes'] ?? 0) as int,
      likedByMe: (j['likedByMe'] ?? false) as bool,
      comments: comments,
      isDeleted: (j['isDeleted'] ?? false) as bool,
      imageAsset: j['imageAsset'] as String?,
      imageBytes: bytes,
    );
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}