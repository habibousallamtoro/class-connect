import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:class_connect/features/feed/data/mock_feed_data.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';

class FeedStore {
  FeedStore._();
  static final FeedStore instance = FeedStore._();

  static const _prefsKey = 'cc_feed_items_v1';

  final ValueNotifier<List<FeedItem>> items =
      ValueNotifier<List<FeedItem>>(List<FeedItem>.from(mockFeedItems));

  bool _loaded = false;

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);

    if (raw == null || raw.trim().isEmpty) {
      // Première fois : seed + save pour figer l’état initial
      await _save();
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .whereType<Map>()
            .map((m) => FeedItem.fromJson(m.cast<String, dynamic>()))
            .toList();
        items.value = list;
      }
    } catch (_) {
      // si JSON cassé -> reset propre
      items.value = List<FeedItem>.from(mockFeedItems);
      await _save();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.value.map((e) => e.toJson()).toList());
    await prefs.setString(_prefsKey, raw);
  }

  Future<void> add(FeedItem item) async {
    items.value = [item, ...items.value];
    await _save();
  }

  Future<void> deleteById(String id) async {
    items.value = items.value
        .map((e) => e.id == id ? e.copyWith(isDeleted: true) : e)
        .toList();
    await _save();
  }

  Future<void> toggleLike(String id) async {
    items.value = items.value.map((e) {
      if (e.id != id) return e;
      final nowLiked = !e.likedByMe;
      final newLikes = (e.likes + (nowLiked ? 1 : -1)).clamp(0, 1 << 30);
      return e.copyWith(likedByMe: nowLiked, likes: newLikes);
    }).toList();
    await _save();
  }

  Future<void> addComment({
    required String itemId,
    required String authorName,
    required String authorInitials,
    required String text,
  }) async {
    final t = text.trim();
    if (t.isEmpty) return;

    final c = FeedComment(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorName,
      authorInitials: authorInitials,
      text: t,
      createdAt: DateTime.now(),
    );

    items.value = items.value.map((e) {
      if (e.id != itemId) return e;
      return e.copyWith(comments: [...e.comments, c]);
    }).toList();

    await _save();
  }

  // (optionnel) reset si besoin
  Future<void> resetToMock() async {
    items.value = List<FeedItem>.from(mockFeedItems);
    await _save();
  }
}