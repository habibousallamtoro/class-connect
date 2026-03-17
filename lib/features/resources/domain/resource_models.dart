import 'package:flutter/material.dart';

class SubjectFolder {
  final String id;
  final String title;
  final int fileCount;
  final Color color;
  final IconData icon;

  const SubjectFolder({
    required this.id,
    required this.title,
    required this.fileCount,
    required this.color,
    required this.icon,
  });
}

class RecentDocument {
  final String id;
  final String title;
  final String subtitle;
  final String size;
  final Color color;
  final IconData icon;

  const RecentDocument({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.size,
    required this.color,
    required this.icon,
  });
}