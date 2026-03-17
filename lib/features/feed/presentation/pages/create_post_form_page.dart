import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:class_connect/features/feed/data/feed_store.dart';
import 'package:class_connect/features/feed/domain/feed_item.dart';

class CreatePostFormPage extends StatefulWidget {
  final String authorName;
  final String authorInitials;

  const CreatePostFormPage({
    super.key,
    this.authorName = 'Habibou Sall',
    this.authorInitials = 'HS',
  });

  @override
  State<CreatePostFormPage> createState() => _CreatePostFormPageState();
}

class _CreatePostFormPageState extends State<CreatePostFormPage> {
  final _captionCtrl = TextEditingController();

  // fallback assets si l’utilisateur ne choisit rien
  final List<String> _assets = const [
    'assets/images/welcome_illustration.png',
    'assets/images/onboarding_2_illustration.png',
    'assets/images/empty_post_robot.png',
  ];

  String? _selectedAsset;
  Uint8List? _pickedBytes;
  String? _pickedName;

  @override
  void initState() {
    super.initState();
    _selectedAsset = _assets.first;
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromDevice() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // ✅ bytes -> marche sur web aussi
    );
    if (res == null || res.files.isEmpty) return;

    final f = res.files.first;
    if (f.bytes == null) return;

    setState(() {
      _pickedBytes = f.bytes!;
      _pickedName = f.name;
      _selectedAsset = null; // priorité au fichier user
    });
  }

  void _selectAsset(String a) {
    setState(() {
      _selectedAsset = a;
      _pickedBytes = null;
      _pickedName = null;
    });
  }

  void _submit() {
    final caption = _captionCtrl.text.trim();

    final item = FeedItem(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      kind: FeedKind.post,
      authorName: widget.authorName,
      authorInitials: widget.authorInitials,
      title: 'Post',
      body: caption.isEmpty ? 'Nouveau post' : caption,
      createdAt: DateTime.now(),
      likes: 0,
      likedByMe: false,
      comments: const <FeedComment>[],
      imageAsset: _pickedBytes == null ? _selectedAsset : null,
      imageBytes: _pickedBytes,
    );

    FeedStore.instance.add(item);
    Navigator.pop(context);
  }

  Widget _preview() {
    if (_pickedBytes != null) {
      return Image.memory(_pickedBytes!, fit: BoxFit.cover);
    }
    if (_selectedAsset != null) {
      return Image.asset(_selectedAsset!, fit: BoxFit.cover);
    }
    return const Center(child: Text('Aucune image'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un post'),
        actions: [
          TextButton(
            onPressed: _submit,
            child: const Text('Publier'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _preview(),
                ),
              ),
              const SizedBox(height: 12),

              // Caption
              TextField(
                controller: _captionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Écris une légende...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Pick from device
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: _pickFromDevice,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_pickedName == null ? 'Choisir une image (machine)' : 'Image: $_pickedName'),
                ),
              ),

              const SizedBox(height: 14),
              const Text('Ou choisir un visuel (démo)', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),

              // Asset grid (démo)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _assets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, i) {
                  final a = _assets[i];
                  final isOn = _selectedAsset == a && _pickedBytes == null;
                  return InkWell(
                    onTap: () => _selectAsset(a),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isOn ? Theme.of(context).colorScheme.primary : Colors.black12,
                          width: isOn ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(a, fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}