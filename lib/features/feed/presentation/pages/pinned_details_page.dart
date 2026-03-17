import 'package:flutter/material.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class PinnedDetailsArgs {
  final String title;
  final String subtitle;
  final List<FeedItem> items;

  const PinnedDetailsArgs({
    required this.title,
    required this.subtitle,
    required this.items,
  });
}

class PinnedDetailsPage extends StatelessWidget {
  const PinnedDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! PinnedDetailsArgs) {
      return const Scaffold(
        body: Center(child: Text('PinnedDetailsArgs manquant')),
      );
    }

    final list = args.items.where((e) => e.isPinned && !e.isDeleted).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFF6FF),
        elevation: 0,
        title: Text(args.title, style: const TextStyle(fontWeight: FontWeight.w900)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final item = list[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HoverableCard(
              onTap: () {},
              baseColor: Colors.white,
              hoverColor: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.authorName, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(item.message),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}