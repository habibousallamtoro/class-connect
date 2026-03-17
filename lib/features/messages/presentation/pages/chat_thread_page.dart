import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:class_connect/shared/widgets/app_icon_bubble.dart';
import 'package:class_connect/shared/widgets/app_scaffold.dart';
import '../../data/messages_store.dart';
import '../../domain/message_models.dart';
import '../../utils/time_fmt.dart';

class ChatThreadPage extends StatefulWidget {
  final String conversationId;
  const ChatThreadPage({super.key, required this.conversationId});

  @override
  State<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends State<ChatThreadPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    MessagesStore.instance.initMockIfNeeded();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToBottom());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;

    MessagesStore.instance.sendMessage(widget.conversationId, t);

    _ctrl.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendFile() async {
    final result = await FilePicker.platform.pickFiles();

    if (result == null) return;

    final file = result.files.first;

    final msg = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: widget.conversationId,
      text: '',
      type: MessageType.file,
      fileName: file.name,
      fileSize: '${(file.size / 1024 / 1024).toStringAsFixed(1)} MB',
      createdAt: DateTime.now(),
      fromMe: true,
    );

    MessagesStore.instance.addRawMessage(widget.conversationId, msg);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ValueListenableBuilder<List<Conversation>>(
      valueListenable: MessagesStore.instance.conversations,
      builder: (context, list, _) {
        final conv = MessagesStore.instance.getConversation(widget.conversationId);

        if (conv == null) {
          return AppScaffold(
            appBar: AppBar(title: const Text('Chat')),
            body: const Center(child: Text('Conversation introuvable')),
          );
        }

        return AppScaffold(
          body: SafeArea(
            child: Column(
              children: [

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      AppIconBubble(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      _Avatar(initials: conv.contact.initials, size: 44),
                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              conv.contact.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'en ligne',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      AppIconBubble(icon: Icons.videocam_outlined, onTap: () {}),
                      const SizedBox(width: 8),
                      AppIconBubble(icon: Icons.info_outline, onTap: () {}),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    itemCount: conv.messages.length,
                    itemBuilder: (context, i) {
                      final m = conv.messages[i];

                      final showDay =
                          i == 0 || !_sameDay(conv.messages[i - 1].createdAt, m.createdAt);

                      return Column(
                        children: [
                          if (showDay) _DayChip(dayLabel(m.createdAt)),
                          _Bubble(message: m),
                        ],
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [

                      AppIconBubble(
                        icon: Icons.add,
                        onTap: _sendFile,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          minLines: 1,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText: 'Écrire un message...',
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),

                      const SizedBox(width: 10),

                      SizedBox(
                        height: 52,
                        width: 56,
                        child: FilledButton(
                          onPressed: _send,
                          child: const Icon(Icons.send),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final me = message.fromMe;

    final bubbleColor = me ? const Color(0xFF2F6BFF) : cs.surface;
    final textColor = me ? Colors.white : cs.onSurface;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(me ? 18 : 6),
      bottomRight: Radius.circular(me ? 6 : 18),
    );

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: radius,
        ),
        constraints: const BoxConstraints(maxWidth: 320),
        child: _content(textColor),
      ),
    );
  }

  Widget _content(Color textColor) {

    if (message.type == MessageType.file) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [

                const Icon(Icons.insert_drive_file, color: Colors.white),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    message.fileName ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const Icon(Icons.download, color: Colors.white),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Text(
            message.fileSize ?? '',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          message.text,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formatHm(message.createdAt),
          style: TextStyle(
            fontSize: 11,
            color: textColor.withOpacity(.7),
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  final double size;

  const _Avatar({required this.initials, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: cs.primary,
          fontWeight: FontWeight.w900,
          fontSize: size * .36,
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String text;
  const _DayChip(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: cs.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayLabel(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(d).inDays;

  if (diff == 0) return 'Aujourd’hui';
  if (diff == 1) return 'Hier';

  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
}