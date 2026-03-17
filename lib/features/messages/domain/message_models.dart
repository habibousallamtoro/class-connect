import 'package:flutter/foundation.dart';

enum MessageType { text, file, image }

@immutable
class Contact {
  final String id;
  final String name;
  final String initials;

  const Contact({
    required this.id,
    required this.name,
    required this.initials,
  });

  Contact copyWith({String? id, String? name, String? initials}) => Contact(
        id: id ?? this.id,
        name: name ?? this.name,
        initials: initials ?? this.initials,
      );
}

@immutable
class ChatMessage {
  final String id;
  final String conversationId;

  final String text;

  final MessageType type;

  final String? fileName;
  final String? fileSize;
  final String? fileUrl;

  final DateTime createdAt;
  final bool fromMe;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.text,
    required this.createdAt,
    required this.fromMe,
    this.type = MessageType.text,
    this.fileName,
    this.fileSize,
    this.fileUrl,
  });
}

@immutable
class Conversation {
  final String id;
  final Contact contact;
  final List<ChatMessage> messages;
  final int unreadCount;

  const Conversation({
    required this.id,
    required this.contact,
    required this.messages,
    required this.unreadCount,
  });

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  Conversation copyWith({
    Contact? contact,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) =>
      Conversation(
        id: id,
        contact: contact ?? this.contact,
        messages: messages ?? this.messages,
        unreadCount: unreadCount ?? this.unreadCount,
      );
}