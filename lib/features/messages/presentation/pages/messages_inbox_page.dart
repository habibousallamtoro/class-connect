// lib/features/messages/presentation/pages/messages_inbox_page.dart
import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/shared/widgets/app_icon_bubble.dart';
import 'package:class_connect/shared/widgets/app_scaffold.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';
import '../../data/messages_store.dart';
import '../../domain/message_models.dart';
import '../../utils/time_fmt.dart';

class MessagesInboxPage extends StatefulWidget {
  const MessagesInboxPage({super.key});

  @override
  State<MessagesInboxPage> createState() => _MessagesInboxPageState();
}

class _MessagesInboxPageState extends State<MessagesInboxPage> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    MessagesStore.instance.initMockIfNeeded();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openContacts() {
    Navigator.pushNamed(context, AppRoutes.contacts);
  }

  void _openChat(Conversation conv) {
    MessagesStore.instance.markRead(conv.id);
    Navigator.pushNamed(context, AppRoutes.chatThread, arguments: conv.id);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = _searchCtrl.text.trim().toLowerCase();

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Messages', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          AppIconBubble(
            icon: Icons.edit,
            tooltip: 'Nouveau chat',
            onTap: _openContacts,
          ),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openContacts,
        child: const Icon(Icons.chat_bubble_outline),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Rechercher',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<Conversation>>(
              valueListenable: MessagesStore.instance.conversations,
              builder: (context, list, _) {
                final filtered = q.isEmpty
                    ? list
                    : list.where((c) {
                        final hay = (c.contact.name + ' ' + (c.lastMessage?.text ?? '')).toLowerCase();
                        return hay.contains(q);
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucune conversation.',
                      style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final conv = filtered[i];
                    final last = conv.lastMessage;

                    return HoverableCard(
                      onTap: () => _openChat(conv),
                      borderRadius: BorderRadius.circular(20),
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        children: [
                          _Avatar(initials: conv.contact.initials),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  conv.contact.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  last?.text ?? 'Nouveau message',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: conv.unreadCount > 0 ? FontWeight.w800 : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                last == null ? '' : formatHm(last.createdAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: conv.unreadCount > 0 ? cs.primary : cs.onSurfaceVariant,
                                  fontWeight: conv.unreadCount > 0 ? FontWeight.w900 : FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (conv.unreadCount > 0)
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: cs.primary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    conv.unreadCount.toString(),
                                    style: TextStyle(
                                      color: cs.onPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(height: 22),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.primary.withOpacity(.18)),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: cs.primary,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
      ),
    );
  }
}