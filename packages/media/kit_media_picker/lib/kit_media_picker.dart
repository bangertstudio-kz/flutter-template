import 'package:image_picker/image_picker.dart';

export 'package:image_picker/image_picker.dart' show XFile;

/// Photos from the gallery or the camera.
abstract interface class MediaPicker {
  /// Up to [max] photos from the gallery; empty when cancelled.
  Future<List<XFile>> pickImages({int max = 10});

  /// One photo from the camera; null when cancelled.
  Future<XFile?> takePhoto();
}

/// [MediaPicker] over image_picker. Images are downscaled to [maxSide] px.
class ImagePickerMediaPicker implements MediaPicker {
  ImagePickerMediaPicker({this.maxSide = 2048, this.quality = 85});

  final double maxSide;
  final int quality;
  final _picker = ImagePicker();

  @override
  Future<List<XFile>> pickImages({int max = 10}) async {
    if (max == 1) {
      final one = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: quality,
      );
      return [?one];
    }
    return _picker.pickMultiImage(
      limit: max,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: quality,
    );
  }

  @override
  Future<XFile?> takePhoto() => _picker.pickImage(
    source: ImageSource.camera,
    maxWidth: maxSide,
    maxHeight: maxSide,
    imageQuality: quality,
  );
}
