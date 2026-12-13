import 'dart:io';
import 'dart:typed_data';

class PrepareContentArgs {
  final File file;
  final Uint8List? thumbnail;

  const PrepareContentArgs({
    required this.file,
    this.thumbnail,
  });
}