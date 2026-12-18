import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Thrown when the camera or gallery cannot be used (for example the user
/// denied the permission). The screen shows [message] in a SnackBar.
class ImageServiceException implements Exception {
  ImageServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// LW13: camera + gallery with image_picker.
/// The chosen photo is COPIED into the app's documents folder, because the
/// file image_picker returns lives in a temporary cache that can be cleaned.
class ImageService {
  ImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Returns the path of the saved copy, or null when the user cancelled.
  Future<String?> pickPhoto(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (picked == null) return null; // the user closed the camera/gallery

      final folder = await getApplicationDocumentsDirectory();
      final fileName = 'moment_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final saved = await File(picked.path).copy('${folder.path}/$fileName');
      return saved.path;
    } on PlatformException catch (e) {
      // e.g. camera_access_denied / photo_access_denied
      final what = source == ImageSource.camera ? 'camera' : 'gallery';
      throw ImageServiceException(
        'Access to the $what was denied or is not available. '
        'You can allow it in the phone settings. (${e.code})',
      );
    } on FileSystemException {
      throw ImageServiceException('The photo could not be saved on this device.');
    }
  }

  /// Deletes the saved photo of a removed moment. Errors are ignored.
  Future<void> deletePhoto(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // nothing to do: the diary entry is already removed
    }
  }
}
