/// Photos from the gallery or the camera behind [MediaPicker]; files are
/// cross_file [XFile]s. Providers live in `kit_media_picker_<provider>`.
library;

import 'package:cross_file/cross_file.dart';

export 'package:cross_file/cross_file.dart' show XFile;

/// Photos from the gallery or the camera.
abstract interface class MediaPicker {
  /// Returns up to [limit] photos from the gallery (at least 1); empty when
  /// cancelled.
  Future<List<XFile>> pickImages({int limit = 10});

  /// Returns one photo from the camera; null when cancelled.
  Future<XFile?> takePhoto();
}
