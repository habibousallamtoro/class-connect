// lib/features/messages/presentation/pages/contacts_page.dart
import 'package:flutter/material.dart';
import 'package:class_connect/core/routes/app_routes.dart';
import '../../data/messages_store.dart';
import '../../domain/message_models.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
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

  void _open(Contact c) {
    final conv = MessagesStore.instance.ensureConversationForContact(c);
    Navigator.pushNamed(context, AppRoutes.chatThread, arguments: conv.id);
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    final a = parts.first.isNotEmpty ? parts.first[0] : '?';
    final b = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (a + b).toUpperCase();
  }

  Future<void> _addContact() async {
    final ctrl = TextEditingController();
    final created = await showDialog<Contact?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau contact'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nom complet',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              final contact = Contact(
                id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                name: name,
                initials: _initials(name),
              );
              Navigator.pop(ctx, contact);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (created == null) return;

    MessagesStore.instance.addContact(created);
    // Crée une conversation vide direct (WhatsApp-like).
    MessagesStore.instance.ensureConversationForContact(created);
    // Ouvre direct le chat.
    _open(created);
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Ajouter',
            onPressed: _addContact,
            icon: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un contact',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<Contact>>(
              valueListenable: MessagesStore.instance.contacts,
              builder: (context, list, _) {
                final filtered = q.isEmpty
                    ? list
                    : list.where((c) => c.name.toLowerCase().contains(q)).toList();

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 84,
                    endIndent: 16,
                    color: Theme.of(context).dividerColor.withOpacity(.5),
                  ),
                  itemBuilder: (context, i) {
                    final c = filtered[i];
                    return ListTile(
                      onTap: () => _open(c),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: _Avatar(initials: c.initials),
                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      trailing: const Icon(Icons.chevron_right),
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
    final bg = Theme.of(context).colorScheme.primary.withOpacity(.12);
    final fg = Theme.of(context).colorScheme.primary;

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
      ),
    );
  }
}