import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';
import 'package:class_connect/shared/widgets/app_pill.dart';
import 'package:class_connect/shared/widgets/app_scaffold.dart';
import 'package:class_connect/shared/widgets/hoverable_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

enum SearchFilter { all, chats, annonces, questions, posts }

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  Timer? _debounce;
  String _query = '';
  SearchFilter _filter = SearchFilter.all;

  static const _prefsKey = 'classconnect_recent_searches';
  List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    FeedStore.instance.init();
    _loadRecent();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList(_prefsKey) ?? <String>[];
    if (!mounted) return;
    setState(() => _recent = list);
  }

  Future<void> _saveRecent(String q) async {
    final trimmed = q.trim();
    if (trimmed.isEmpty) return;

    final next = <String>[
      trimmed,
      ..._recent.where((e) => e.toLowerCase() != trimmed.toLowerCase()),
    ];
    final capped = next.take(10).toList();

    final p = await SharedPreferences.getInstance();
    await p.setStringList(_prefsKey, capped);

    if (!mounted) return;
    setState(() => _recent = capped);
  }

  Future<void> _clearRecent() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_prefsKey);
    if (!mounted) return;
    setState(() => _recent = []);
  }

  void _applyQuery(String q, {bool save = true}) {
    final trimmed = q.trim();
    _ctrl.text = trimmed;
    _ctrl.selection =
        TextSelection.fromPosition(TextPosition(offset: trimmed.length));
    setState(() => _query = trimmed);
    if (save) _saveRecent(trimmed);
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      final q = v.trim();
      if (!mounted) return;
      setState(() => _query = q);
    });
  }

  void _submitSearch() {
    final q = _ctrl.text.trim();
    setState(() => _query = q);
    _saveRecent(q);
    _focus.unfocus();
  }

  bool _kindAllowed(FeedKind k) {
    switch (_filter) {
      case SearchFilter.all:
        return true;
      case SearchFilter.chats:
        return k == FeedKind.chat;
      case SearchFilter.annonces:
        return k == FeedKind.annonce;
      case SearchFilter.questions:
        return k == FeedKind.question;
      case SearchFilter.posts:
        return k == FeedKind.post;
    }
  }

  bool _matches(FeedItem it, String q) {
    if (q.isEmpty) return true;
    final qq = q.toLowerCase();
    final hay = [
      it.authorName,
      it.authorInitials,
      it.title,
      it.body,
      _kindLabel(it.kind),
    ].join(' ').toLowerCase();
    return hay.contains(qq);
  }

  List<FeedItem> _results(List<FeedItem> all) {
    final q = _query;
    final list = all
        .where((it) => !it.isDeleted)
        .where((it) => _kindAllowed(it.kind))
        .where((it) => _matches(it, q))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void _openResult(FeedItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultDetailsPage(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppScaffold(
      appBar: AppBar(
        title: const Text(
          'Recherche',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: _SearchBar(
              controller: _ctrl,
              focusNode: _focus,
              onChanged: _onChanged,
              onClear: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
              onSubmitted: (_) => _submitSearch(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AppPill(
                    label: 'Tout',
                    selected: _filter == SearchFilter.all,
                    onTap: () => setState(() => _filter = SearchFilter.all),
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Chats',
                    selected: _filter == SearchFilter.chats,
                    onTap: () => setState(() => _filter = SearchFilter.chats),
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Annonces',
                    selected: _filter == SearchFilter.annonces,
                    onTap: () =>
                        setState(() => _filter = SearchFilter.annonces),
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Questions',
                    selected: _filter == SearchFilter.questions,
                    onTap: () =>
                        setState(() => _filter = SearchFilter.questions),
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Posts',
                    selected: _filter == SearchFilter.posts,
                    onTap: () => setState(() => _filter = SearchFilter.posts),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<FeedItem>>(
              valueListenable: FeedStore.instance.items,
              builder: (context, all, _) {
                final results = _results(all);

                if (_query.isEmpty) {
                  final latest = (all
                          .where((e) => !e.isDeleted)
                          .toList()
                        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
                      .take(8)
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                    children: [
                      if (_recent.isNotEmpty) ...[
                        _SectionHeader(
                          title: 'Recherches récentes',
                          trailing: TextButton(
                            onPressed: _clearRecent,
                            child: const Text('Effacer'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _recent
                              .map(
                                (q) => ActionChip(
                                  label: Text(q),
                                  onPressed: () => _applyQuery(q),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      const _SectionHeader(
                        title: 'Suggestions',
                        trailing: SizedBox.shrink(),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SuggestionChip(
                            text: 'Flutter',
                            onTap: () => _applyQuery('Flutter'),
                          ),
                          _SuggestionChip(
                            text: 'SQLite',
                            onTap: () => _applyQuery('SQLite'),
                          ),
                          _SuggestionChip(
                            text: 'Devoirs',
                            onTap: () => _applyQuery('Devoirs'),
                          ),
                          _SuggestionChip(
                            text: 'Examen',
                            onTap: () => _applyQuery('Examen'),
                          ),
                          _SuggestionChip(
                            text: 'Projet',
                            onTap: () => _applyQuery('Projet'),
                          ),
                          _SuggestionChip(
                            text: 'UI',
                            onTap: () => _applyQuery('UI'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const _SectionHeader(
                        title: 'Derniers contenus',
                        trailing: SizedBox.shrink(),
                      ),
                      const SizedBox(height: 8),
                      ...latest.map(
                        (it) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ResultCard(
                            item: it,
                            query: '',
                            badgeColor: cs.primary,
                            onTap: () => _openResult(it),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                if (results.isEmpty) {
                  return _EmptyState(query: _query);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  itemCount: results.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          '${results.length} résultat(s)',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    }
                    final it = results[i - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ResultCard(
                        item: it,
                        query: _query,
                        badgeColor: cs.primary,
                        onTap: () => _openResult(it),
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

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<String>? onSubmitted;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return HoverableCard(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Icon(Icons.search, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: const InputDecoration(
                hintText:
                    'Rechercher un message, une annonce, une question, un post...',
                border: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, v, _) {
              final hasText = v.text.trim().isNotEmpty;
              if (!hasText) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Effacer',
                onPressed: onClear,
                icon: Icon(Icons.close, color: cs.onSurfaceVariant),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _SuggestionChip({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(text), onPressed: onTap);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget trailing;

  const _SectionHeader({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        trailing,
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final FeedItem item;
  final String query;
  final Color badgeColor;
  final VoidCallback onTap;

  const _ResultCard({
    required this.item,
    required this.query,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = _subtitleForItem(item);
    final title = _titleForItem(item);

    return HoverableCard(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(initials: item.authorInitials),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.authorName,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _Badge(text: _kindLabel(item.kind), color: badgeColor),
                    const SizedBox(width: 10),
                    Text(
                      _timeLabel(item.createdAt),
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _HighlightedText(
                  text: title,
                  query: query,
                  maxLines: 2,
                  bold: true,
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _HighlightedText(
                    text: subtitle,
                    query: query,
                    maxLines: 3,
                    bold: false,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.thumb_up_alt_outlined,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.likes}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.commentsCount}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (item.kind == FeedKind.post && item.imageAsset != null) ...[
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                item.imageAsset!,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final int maxLines;
  final bool bold;

  const _HighlightedText({
    required this.text,
    required this.query,
    required this.maxLines,
    required this.bold,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final style = TextStyle(
      fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
      color: bold ? cs.onSurface : cs.onSurfaceVariant,
      height: 1.25,
    );

    final q = query.trim();
    if (q.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final lowText = text.toLowerCase();
    final lowQ = q.toLowerCase();
    final idx = lowText.indexOf(lowQ);

    if (idx < 0) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final before = text.substring(0, idx);
    final match = text.substring(idx, idx + q.length);
    final after = text.substring(idx + q.length);

    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: style.copyWith(decoration: TextDecoration.underline),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 12,
          color: color,
        ),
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
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.primary.withOpacity(.18), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(fontWeight: FontWeight.w900, color: cs.primary),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: cs.onSurfaceVariant.withOpacity(.7),
            ),
            const SizedBox(height: 12),
            const Text(
              'Aucun résultat',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              'Aucun contenu ne correspond à "$query".',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchResultDetailsPage extends StatelessWidget {
  final FeedItem item;

  const SearchResultDetailsPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          _kindLabel(item.kind),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HoverableCard(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Avatar(initials: item.authorInitials),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_kindLabel(item.kind)} • ${_timeLabel(item.createdAt)}',
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (item.title.trim().isNotEmpty &&
                    item.kind != FeedKind.chat &&
                    item.kind != FeedKind.post) ...[
                  const SizedBox(height: 16),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      height: 1.25,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  item.body,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    color: Color(0xFF334155),
                  ),
                ),
                if (item.kind == FeedKind.post &&
                    (item.imageBytes != null || item.imageAsset != null)) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: item.imageBytes != null
                          ? Image.memory(item.imageBytes!, fit: BoxFit.cover)
                          : Image.asset(item.imageAsset!, fit: BoxFit.cover),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(Icons.thumb_up_alt_outlined,
                        size: 18, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      '${item.likes}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.chat_bubble_outline,
                        size: 18, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      '${item.commentsCount}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (item.comments.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Commentaires',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            ...item.comments.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Avatar(initials: c.authorInitials),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.authorName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _kindLabel(FeedKind k) {
  switch (k) {
    case FeedKind.chat:
      return 'Chat';
    case FeedKind.annonce:
      return 'Annonce';
    case FeedKind.question:
      return 'Question';
    case FeedKind.post:
      return 'Post';
  }
}

String _titleForItem(FeedItem it) {
  if (it.kind == FeedKind.chat) return it.body;
  if (it.kind == FeedKind.post) return it.body;
  return it.title;
}

String _subtitleForItem(FeedItem it) {
  if (it.kind == FeedKind.chat) return '';
  if (it.kind == FeedKind.post) return '';
  return it.body;
}

String _timeLabel(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 1) return 'à l’instant';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  return '${diff.inDays} j';
}