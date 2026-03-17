import 'dart:async';
import 'package:flutter/foundation.dart';
import '../domain/message_models.dart';
import 'mock_messages.dart';

class MessagesStore {
  MessagesStore._();
  static final MessagesStore instance = MessagesStore._();

  final ValueNotifier<List<Conversation>> conversations =
      ValueNotifier<List<Conversation>>(<Conversation>[]);

  final ValueNotifier<List<Contact>> contacts =
      ValueNotifier<List<Contact>>(<Contact>[]);

  bool _inited = false;

  void initMockIfNeeded() {
    if (_inited) return;
    _inited = true;

    contacts.value = buildMockContacts();
    conversations.value = buildMockConversations();
  }

  Conversation? getConversation(String id) {
    final list = conversations.value;

    for (final c in list) {
      if (c.id == id) return c;
    }

    return null;
  }

  void markRead(String conversationId) {
    final list = conversations.value;
    final idx = list.indexWhere((c) => c.id == conversationId);
    if (idx < 0) return;

    final updated = list[idx].copyWith(unreadCount: 0);
    final next = [...list]..[idx] = updated;

    conversations.value = _sorted(next);
  }

  void addContact(Contact contact) {
    contacts.value = [...contacts.value, contact];
  }

  Conversation ensureConversationForContact(Contact contact) {
    final existing = getConversation(contact.id);
    if (existing != null) return existing;

    final conv = Conversation(
      id: contact.id,
      contact: contact,
      messages: const [],
      unreadCount: 0,
    );

    final next = [conv, ...conversations.value];
    conversations.value = _sorted(next);

    return conv;
  }

  void sendMessage(String conversationId, String text) {
    final t = text.trim();
    if (t.isEmpty) return;

    final list = conversations.value;
    final idx = list.indexWhere((c) => c.id == conversationId);
    if (idx < 0) return;

    final conv = list[idx];

    final msg = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      text: t,
      createdAt: DateTime.now(),
      fromMe: true,
      type: MessageType.text,
    );

    final updated = conv.copyWith(messages: [...conv.messages, msg]);
    final next = [...list]..[idx] = updated;
    conversations.value = _sorted(next);

    // ✅ Si on écrit à l’IA, elle répond automatiquement
    if (conversationId == aiContactId) {
      _replyFromAi(userPrompt: t);
    }
  }

  void addRawMessage(String conversationId, ChatMessage msg) {
    final list = conversations.value;
    final idx = list.indexWhere((c) => c.id == conversationId);
    if (idx < 0) return;

    final conv = list[idx];

    final updated = conv.copyWith(
      messages: [...conv.messages, msg],
    );

    final next = [...list]..[idx] = updated;
    conversations.value = _sorted(next);
  }

  void _replyFromAi({required String userPrompt}) {
    Future.delayed(const Duration(milliseconds: 900), () {
      final list = conversations.value;
      final idx = list.indexWhere((c) => c.id == aiContactId);
      if (idx < 0) return;

      final conv = list[idx];

      final aiMsg = ChatMessage(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: aiContactId,
        text: buildAiReply(userPrompt),
        createdAt: DateTime.now(),
        fromMe: false,
        type: MessageType.text,
      );

      final updated = conv.copyWith(
        messages: [...conv.messages, aiMsg],
        unreadCount: conv.unreadCount + 1,
      );

      final next = [...list]..[idx] = updated;
      conversations.value = _sorted(next);
    });
  }

  List<Conversation> _sorted(List<Conversation> list) {
    final copy = [...list];

    copy.sort((a, b) {
      final at =
          a.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt =
          b.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

      return bt.compareTo(at);
    });

    return copy;
  }
}