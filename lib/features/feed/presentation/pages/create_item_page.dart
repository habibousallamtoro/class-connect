import 'package:flutter/material.dart';
import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';

class CreateItemPage extends StatefulWidget {
  final FeedKind kind;
  final String authorName;
  final String authorInitials;

  const CreateItemPage({
    super.key,
    required this.kind,
    this.authorName = 'Habibou Sall',
    this.authorInitials = 'HS',
  });

  @override
  State<CreateItemPage> createState() => _CreateItemPageState();
}

class _CreateItemPageState extends State<CreateItemPage> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  String _pageTitle() {
    switch (widget.kind) {
      case FeedKind.chat:
        return 'Créer un message';
      case FeedKind.annonce:
        return 'Créer une annonce';
      case FeedKind.question:
        return 'Poser une question';
      case FeedKind.post:
        return 'Créer un post';
    }
  }

  String _titleHint() {
    switch (widget.kind) {
      case FeedKind.chat:
        return 'Titre (optionnel)';
      case FeedKind.annonce:
        return 'Titre de l’annonce';
      case FeedKind.question:
        return 'Titre de la question';
      case FeedKind.post:
        return 'Titre';
    }
  }

  String _bodyHint() {
    switch (widget.kind) {
      case FeedKind.chat:
        return 'Écrire un message au groupe...';
      case FeedKind.annonce:
        return 'Détails de l’annonce...';
      case FeedKind.question:
        return 'Décris ta question clairement...';
      case FeedKind.post:
        return 'Texte...';
    }
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    if (widget.kind == FeedKind.chat) {
      if (body.isEmpty) return;
    } else {
      if (title.isEmpty || body.isEmpty) return;
    }

    final item = FeedItem(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      kind: widget.kind,
      authorName: widget.authorName,
      authorInitials: widget.authorInitials,
      title: widget.kind == FeedKind.chat ? 'Message' : title,
      body: body,
      createdAt: DateTime.now(),
      likes: 0,
      likedByMe: false,
      comments: const [],
    );

    FeedStore.instance.add(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final showTitle = widget.kind != FeedKind.chat;

    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitle()),
        actions: [
          TextButton(onPressed: _submit, child: const Text('Publier')),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (showTitle) ...[
              TextField(
                controller: _titleCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: _titleHint(),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: TextField(
                controller: _bodyCtrl,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: _bodyHint(),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}