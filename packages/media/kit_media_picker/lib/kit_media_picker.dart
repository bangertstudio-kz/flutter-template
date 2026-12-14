import 'package:cross_file/cross_file.dart';

export 'package:cross_file/cross_file.dart' show XFile;

/// Photos from the gallery or the camera.
abstract interface class MediaPicker {
  /// Up to [max] photos from the gallery; empty when cancelled.
  Future<List<XFile>> pickImages({int max = 10});

  /// One photo from the camera; null when cancelled.
  Future<XFile?> takePhoto();
}
