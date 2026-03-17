import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/messages/data/messages_store.dart';
import 'package:class_connect/features/messages/domain/message_models.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Messages', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Nouveau',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.contacts),
            icon: const Icon(Icons.chat_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.contacts),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder<List<Conversation>>(
        valueListenable: MessagesStore.instance.conversations,
        builder: (context, list, _) {
          final items = List<Conversation>.from(list)..sort((a, b) => b.lastAt.compareTo(a.lastAt));
          if (items.isEmpty) return const Center(child: Text('Aucune discussion.'));

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: HoverableCard(
                  baseColor: Colors.white,
                  hoverColor: const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.chatThread, arguments: c.id);
                  },
                  child: Row(
                    children: [
                      _Avatar(initials: c.peer.initials),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.peer.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(
                              c.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _timeLabel(c.lastAt),
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          if (c.unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1677FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${c.unreadCount}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(initials, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
    );
  }
}

String _timeLabel(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return 'à l’instant';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  return '${diff.inDays} j';
}