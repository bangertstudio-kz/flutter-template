import 'package:image_picker/image_picker.dart';
import 'package:kit_media_picker/kit_media_picker.dart';

/// [MediaPicker] over image_picker. Images are downscaled to [maxSide] px.
final class ImagePickerMediaPicker implements MediaPicker {
  /// Creates the picker.
  ImagePickerMediaPicker({this.maxSide = 2048, this.quality = 85});

  /// The longest side of a picked image, in pixels.
  final double maxSide;

  /// JPEG quality from 0 to 100.
  final int quality;

  final _picker = ImagePicker();

  @override
  Future<List<XFile>> pickImages({int limit = 10}) {
    assert(limit >= 1, 'limit must be at least 1');
    // image_picker itself turns limit 1 into a single-image pick.
    return _picker.pickMultiImage(
      limit: limit,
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
