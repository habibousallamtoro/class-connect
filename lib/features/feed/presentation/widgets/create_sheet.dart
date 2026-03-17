import 'package:flutter/material.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';

class CreateSheet extends StatelessWidget {
  final FeedKind selected;
  final ValueChanged<FeedKind> onSelected;

  const CreateSheet({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, FeedKind kind) {
      final isOn = selected == kind;
      return ChoiceChip(
        label: Text(label),
        selected: isOn,
        onSelected: (_) => onSelected(kind),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: Colors.black12,
              ),
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Créer',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                chip('Chat', FeedKind.chat),
                chip('Annonce', FeedKind.annonce),
                chip('Question', FeedKind.question),
                chip('Post', FeedKind.post),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context, selected),
                icon: const Icon(Icons.edit),
                label: const Text('Continuer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}