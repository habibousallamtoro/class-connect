import 'package:flutter/material.dart';

import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';
import 'package:class_connect/features/feed/presentation/pages/create_post_form_page.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class PostsPageArgs {
  final List<FeedItem> items;
  final String authorName;

  PostsPageArgs({
    required this.items,
    this.authorName = 'Habibou Sall',
  });
}

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  List<FeedItem> _posts(List<FeedItem> items) {
    final list = items.where((e) => !e.isDeleted && e.kind == FeedKind.post).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> _openCreate(PostsPageArgs args) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.createPostForm,
      arguments: CreatePostFormArgs(items: args.items, authorName: args.authorName),
    );

    if (!mounted) return;

    if (result is FeedItem) {
      args.items.insert(0, result);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rawArgs = ModalRoute.of(context)?.settings.arguments;
    if (rawArgs is! PostsPageArgs) {
      return const Scaffold(body: Center(child: Text('PostsPageArgs manquant')));
    }
    final args = rawArgs;

    final posts = _posts(args.items);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: const Text('Posts', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            onPressed: () => _openCreate(args),
            icon: const Icon(Icons.add),
            tooltip: 'Nouveau post',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: posts.length,
        itemBuilder: (context, i) {
          final p = posts[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HoverableCard(
              onTap: () {},
              baseColor: Colors.white,
              hoverColor: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Avatar(name: p.authorName),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          p.authorName,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _timeLabel(p.createdAt),
                        style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ],
                  ),
                  if (p.mediaBytes != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        p.mediaBytes!,
                        fit: BoxFit.cover,
                        height: 220,
                        width: double.infinity,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    p.message,
                    style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openCreate(args),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.isNotEmpty && parts.first.isNotEmpty ? parts.first[0] : '?';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    final initials = (first + last).toUpperCase();

    return Container(
      width: 40,
      height: 40,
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