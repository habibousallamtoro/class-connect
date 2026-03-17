// lib/features/home/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    FeedStore.instance.init();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'ClassConnect',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: const [
          SizedBox(width: 12),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF2563EB),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          unselectedLabelColor: const Color(0xFF64748B),
          tabs: const [
            Tab(text: "Chats"),
            Tab(text: "Annonces"),
            Tab(text: "Questions"),
            Tab(text: "Posts"),
          ],
        ),
      ),

      body: ValueListenableBuilder<List<FeedItem>>(
        valueListenable: FeedStore.instance.items,
        builder: (context, items, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _FeedList(items, FeedKind.chat),
              _FeedList(items, FeedKind.annonce),
              _FeedList(items, FeedKind.question),
              _FeedList(items, FeedKind.post),
            ],
          );
        },
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: const Color(0xFF94A3B8),
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ""),
        ],
      ),
    );
  }
}

/* ================= FEED LIST ================= */

class _FeedList extends StatelessWidget {
  final List<FeedItem> items;
  final FeedKind filter;

  const _FeedList(this.items, this.filter);

  @override
  Widget build(BuildContext context) {
    final filtered = items.where((e) => e.kind == filter).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text("Aucun contenu"),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final item = filtered[i];
        return _FeedCard(item);
      },
    );
  }
}

/* ================= FEED CARD ================= */

class _FeedCard extends StatelessWidget {
  final FeedItem item;

  const _FeedCard(this.item);

  @override
  Widget build(BuildContext context) {
    final store = FeedStore.instance;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFE2E8F0),
                child: Text(
                  item.authorInitials,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.authorName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                "${DateTime.now().difference(item.createdAt).inMinutes} min",
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                ),
              )
            ],
          ),

          const SizedBox(height: 12),

          Text(
            item.body,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF0F172A),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              IconButton(
                onPressed: () => store.toggleLike(item.id),
                icon: Icon(
                  Icons.thumb_up_alt_outlined,
                  color: item.likedByMe
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF94A3B8),
                ),
              ),
              Text("${item.likes}"),
              const SizedBox(width: 16),
              const Icon(Icons.chat_bubble_outline,
                  color: Color(0xFF94A3B8)),
              const SizedBox(width: 4),
              Text("${item.comments.length}"),
            ],
          )
        ],
      ),
    );
  }
}