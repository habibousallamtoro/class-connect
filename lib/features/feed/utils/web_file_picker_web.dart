import 'dart:async';
import 'dart:typed_data';
import 'dart:html' as html;

class PickedMedia {
  final Uint8List bytes;
  final String name;
  final String mime;

  PickedMedia({
    required this.bytes,
    required this.name,
    required this.mime,
  });
}

class WebFilePicker {
  static Future<PickedMedia?> pickImage() async {
    final input = html.FileUploadInputElement()..accept = 'image/*';
    input.click();

    await input.onChange.first;

    final file = (input.files == null || input.files!.isEmpty) ? null : input.files!.first;
    if (file == null) return null;

    final reader = html.FileReader();
    final completer = Completer<PickedMedia?>();

    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      if (result is! ByteBuffer) {
        completer.complete(null);
        return;
      }
      completer.complete(
        PickedMedia(
          bytes: Uint8List.view(result),
          name: file.name,
          mime: file.type.isEmpty ? 'image/*' : file.type,
        ),
      );
    });

    reader.onError.listen((_) => completer.complete(null));

    reader.readAsArrayBuffer(file);
    return completer.future;
  }
}