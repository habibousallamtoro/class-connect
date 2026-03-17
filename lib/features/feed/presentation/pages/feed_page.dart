import 'package:flutter/material.dart';

import 'package:class_connect/core/routes/app_routes.dart';
import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';
import 'package:class_connect/features/feed/presentation/widgets/create_sheet.dart';
import 'package:class_connect/shared/widgets/app_scaffold.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  int _bottomIndex = 0;
  FeedKind? _selectedFilter; // null = Tous

  @override
  void initState() {
    super.initState();
    FeedStore.instance.init();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateKind(FeedKind kind) async {
    if (kind == FeedKind.post) {
      await Navigator.pushNamed(context, AppRoutes.createPostForm);
      return;
    }
    await Navigator.pushNamed(context, AppRoutes.createItem, arguments: kind);
  }

  Future<void> _openCreateSheet() async {
    FeedKind selected = _selectedFilter ?? FeedKind.chat;

    final picked = await showModalBottomSheet<FeedKind>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return CreateSheet(
              selected: selected,
              onSelected: (k) => setModal(() => selected = k),
            );
          },
        );
      },
    );

    if (picked == null) return;
    await _openCreateKind(picked);
  }

  Future<void> _onBottomChanged(int i) async {
    setState(() => _bottomIndex = i);

    if (i == 0) return;

    if (i == 1) {
      await Navigator.pushNamed(context, AppRoutes.search);
    } else if (i == 2) {
      await _openCreateSheet();
    } else if (i == 3) {
      await Navigator.pushNamed(context, AppRoutes.notifications);
    } else if (i == 4) {
      await Navigator.pushNamed(context, AppRoutes.profile);
    }

    if (!mounted) return;
    setState(() => _bottomIndex = 0);
  }

  void _openComments(FeedItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => _CommentsSheet(itemId: item.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();

    return AppScaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 4),

            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/classconnect_wordmark.png',
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  _HeaderBubble(
                    icon: Icons.chat_bubble_outline,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.messages),
                  ),
                ],
              ),
            ),

            // SEARCH
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F5FA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8EDF5)),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher sur ClassConnect',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF9AA7BA),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                      color: Color(0xFF9AA7BA),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),

            // FILTERS
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPill(
                      label: 'Tous',
                      selected: _selectedFilter == null,
                      onTap: () => setState(() => _selectedFilter = null),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Annonces',
                      selected: _selectedFilter == FeedKind.annonce,
                      onTap: () =>
                          setState(() => _selectedFilter = FeedKind.annonce),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Questions',
                      selected: _selectedFilter == FeedKind.question,
                      onTap: () =>
                          setState(() => _selectedFilter = FeedKind.question),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Posts',
                      selected: _selectedFilter == FeedKind.post,
                      onTap: () =>
                          setState(() => _selectedFilter = FeedKind.post),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: ValueListenableBuilder<List<FeedItem>>(
                valueListenable: FeedStore.instance.items,
                builder: (context, all, _) {
                  List<FeedItem> visible =
                      all.where((e) => !e.isDeleted).toList();

                  if (_selectedFilter != null) {
                    visible = visible
                        .where((e) => e.kind == _selectedFilter)
                        .toList();
                  }

                  if (q.isNotEmpty) {
                    visible = visible.where((e) {
                      final hay =
                          '${e.authorName} ${e.title} ${e.body}'.toLowerCase();
                      return hay.contains(q);
                    }).toList();
                  }

                  visible.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                  if (visible.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun contenu.',
                        style: TextStyle(
                          color: Color(0xFF8A97A8),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final item = visible[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _FeedCard(
                          item: item,
                          onLike: () => FeedStore.instance.toggleLike(item.id),
                          onComment: () => _openComments(item),
                          onDelete: () =>
                              FeedStore.instance.deleteById(item.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        index: _bottomIndex,
        onChanged: _onBottomChanged,
      ),
    );
  }
}

class _HeaderBubble extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderBubble({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE7ECF4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: const Color(0xFF475569),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        selected ? const Color(0xFFFFFFFF) : const Color(0xFFF5F7FB);
    final fg =
        selected ? const Color(0xFF2F6BFF) : const Color(0xFF8A97A8);
    final border =
        selected ? const Color(0xFFD7E4FF) : const Color(0xFFE7ECF4);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  final FeedItem item;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onDelete;

  const _FeedCard({
    required this.item,
    required this.onLike,
    required this.onComment,
    required this.onDelete,
  });

  bool get _isPost => item.kind == FeedKind.post;
  bool get _isQuestion => item.kind == FeedKind.question;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final role = _roleForAuthor(item.authorName);
    final commentsCount = item.comments.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EEF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AuthorAvatar(
                  name: item.authorName,
                  badge: _badgeForAuthor(item.authorName),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (role != null) ...[
                            Text(
                              role,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2F6BFF),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '•',
                              style: TextStyle(
                                color: Color(0xFFB5C0CF),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            'Il y a ${_timeLabel(item.createdAt)}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_MenuAction>(
                  tooltip: 'Actions',
                  onSelected: (a) {
                    if (a == _MenuAction.delete) onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _MenuAction.delete,
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: 10),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(
                    Icons.more_horiz,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            if (!_isPost && item.title.trim().isNotEmpty) ...[
              Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  height: 1.2,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
            ],

            Text(
              item.body,
              style: TextStyle(
                fontSize: _isQuestion ? 13.2 : 12.6,
                fontWeight: _isQuestion ? FontWeight.w800 : FontWeight.w700,
                fontStyle:
                    _isQuestion ? FontStyle.italic : FontStyle.normal,
                height: 1.35,
                color: const Color(0xFF475569),
              ),
            ),

            if (_isPost &&
                (item.imageBytes != null || item.imageAsset != null)) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: item.imageBytes != null
                      ? Image.memory(item.imageBytes!, fit: BoxFit.cover)
                      : Image.asset(item.imageAsset!, fit: BoxFit.cover),
                ),
              ),
            ],

            const SizedBox(height: 10),

            Row(
              children: [
                _ActionMini(
                  icon: item.likedByMe
                      ? Icons.thumb_up
                      : Icons.thumb_up_alt_outlined,
                  value: '${item.likes}',
                  color: item.likedByMe
                      ? cs.primary
                      : const Color(0xFF94A3B8),
                  onTap: onLike,
                ),
                const SizedBox(width: 12),
                _ActionMini(
                  icon: Icons.chat_bubble_outline,
                  value: '$commentsCount',
                  color: const Color(0xFF94A3B8),
                  onTap: onComment,
                ),
                const Spacer(),
                if (_isQuestion)
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      backgroundColor: const Color(0xFFEAF1FF),
                      foregroundColor: const Color(0xFF2F6BFF),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Répondre',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                if (_isPost)
                  const Icon(
                    Icons.share_outlined,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionMini extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _ActionMini({
    required this.icon,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AvatarBadgeType { student, delegate, prof }

class _AuthorAvatar extends StatelessWidget {
  final String name;
  final _AvatarBadgeType badge;

  const _AuthorAvatar({
    required this.name,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);

    IconData badgeIcon;
    Color badgeColor;

    switch (badge) {
      case _AvatarBadgeType.prof:
        badgeIcon = Icons.school;
        badgeColor = const Color(0xFF2F6BFF);
        break;
      case _AvatarBadgeType.delegate:
        badgeIcon = Icons.verified;
        badgeColor = const Color(0xFF10B981);
        break;
      case _AvatarBadgeType.student:
        badgeIcon = Icons.person;
        badgeColor = const Color(0xFF94A3B8);
        break;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FB),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFE7ECF4)),
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12,
              color: Color(0xFF2F6BFF),
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFE7ECF4)),
            ),
            child: Icon(
              badgeIcon,
              size: 10,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _BottomNav({
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 64,
      selectedIndex: index,
      onDestinationSelected: onChanged,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: ''),
        NavigationDestination(icon: Icon(Icons.search), label: ''),
        NavigationDestination(
          icon: Icon(Icons.add_circle_outline),
          label: '',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none),
          label: '',
        ),
        NavigationDestination(icon: Icon(Icons.person_outline), label: ''),
      ],
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final String itemId;
  const _CommentsSheet({required this.itemId});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 4),
            const Text(
              'Commentaires',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ValueListenableBuilder<List<FeedItem>>(
                valueListenable: FeedStore.instance.items,
                builder: (context, all, _) {
                  final item =
                      all.where((e) => e.id == widget.itemId).firstOrNull;
                  final comments = item?.comments ?? const <FeedComment>[];

                  if (comments.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun commentaire.',
                        style: TextStyle(
                          color: Color(0xFF8A97A8),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: comments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final c = comments[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          border: Border.all(color: const Color(0xFFE7ECF4)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFFF5F7FB),
                              foregroundColor: const Color(0xFF2F6BFF),
                              child: Text(
                                c.authorInitials,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          c.authorName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        _timeLabel(c.createdAt),
                                        style: const TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.text,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Écrire un commentaire...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 46,
                    width: 50,
                    child: FilledButton(
                      onPressed: () {
                        final text = _ctrl.text.trim();
                        if (text.isEmpty) return;

                        FeedStore.instance.addComment(
                          itemId: widget.itemId,
                          authorName: 'Habibou Sall',
                          authorInitials: 'HS',
                          text: text,
                        );

                        _ctrl.clear();
                        setState(() {});
                      },
                      child: const Icon(Icons.send, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _timeLabel(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return '1 min';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  return '${diff.inDays} j';
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return '?';
  final first = parts.first.isNotEmpty ? parts.first[0] : '?';
  final last =
      parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

_AvatarBadgeType _badgeForAuthor(String name) {
  final n = name.trim().toLowerCase();
  if (n.contains('prof') || n.contains('dr') || n.contains('doct')) {
    return _AvatarBadgeType.prof;
  }
  if (n.contains('délégué') ||
      n.contains('delegue') ||
      n.contains('admin') ||
      n.contains('administration')) {
    return _AvatarBadgeType.delegate;
  }
  return _AvatarBadgeType.student;
}

String? _roleForAuthor(String name) {
  final n = name.trim().toLowerCase();
  if (n.contains('administration')) return 'ADMIN';
  if (n.contains('délégué') || n.contains('delegue')) return 'DÉLÉGUÉ';
  if (n.contains('prof') || n.contains('dr') || n.contains('doct')) {
    return 'PROF';
  }
  return null;
}

enum _MenuAction { delete }

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}