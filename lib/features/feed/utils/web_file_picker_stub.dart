import 'dart:typed_data';

class PickedFile {
  final String name;
  final Uint8List bytes;

  PickedFile({required this.name, required this.bytes});
}

class WebFilePicker {
  static Future<PickedFile?> pickImage() async {
    // Rien à faire sur mobile pour le moment
    print('WebFilePicker.pickImage() non supporté sur cette plateforme.');
    return null;
  }
}
