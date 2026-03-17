import 'package:flutter/material.dart';
import 'package:class_connect/features/resources/domain/resource_models.dart';

const mockSubjectFolders = <SubjectFolder>[
  SubjectFolder(
    id: 'math',
    title: 'Mathématiques',
    fileCount: 12,
    color: Color(0xFF3B82F6),
    icon: Icons.folder,
  ),
  SubjectFolder(
    id: 'info',
    title: 'Informatique',
    fileCount: 8,
    color: Color(0xFFF97316),
    icon: Icons.folder,
  ),
  SubjectFolder(
    id: 'anglais',
    title: 'Anglais',
    fileCount: 5,
    color: Color(0xFF22C55E),
    icon: Icons.folder,
  ),
  SubjectFolder(
    id: 'physique',
    title: 'Physique',
    fileCount: 3,
    color: Color(0xFFA855F7),
    icon: Icons.folder,
  ),
];

const mockRecentDocuments = <RecentDocument>[
  RecentDocument(
    id: 'doc1',
    title: 'Cours_Algebre_L2.pdf',
    subtitle: 'Ajouté il y a 2h',
    size: '2.4 MB',
    color: Color(0xFFEF4444),
    icon: Icons.picture_as_pdf,
  ),
  RecentDocument(
    id: 'doc2',
    title: 'Intro_Architecture_SI.pptx',
    subtitle: 'Ajouté hier',
    size: '15.1 MB',
    color: Color(0xFFF97316),
    icon: Icons.slideshow,
  ),
  RecentDocument(
    id: 'doc3',
    title: 'TP_Java_Semaine_4.zip',
    subtitle: 'Ajouté le 12 oct.',
    size: '45 MB',
    color: Color(0xFF3B82F6),
    icon: Icons.archive,
  ),
];