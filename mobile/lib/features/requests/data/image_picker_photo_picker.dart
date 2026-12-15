import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../domain/request_repository.dart';

/// Picks and compresses a photo before it reaches the upload pipeline.
///
/// The API re-encodes and strips metadata again; this first pass keeps uploads
/// small on mobile data.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedPhoto?> pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 82,
      requestFullMetadata: false,
    );
    if (file == null) {
      return null;
    }
    final bytes = await file.readAsBytes();
    return PickedPhoto(filename: file.name, bytes: Uint8List.fromList(bytes));
  }
}
