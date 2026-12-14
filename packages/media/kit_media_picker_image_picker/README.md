# kit_media_picker_image_picker

`ImagePickerMediaPicker(maxSide:, quality:)` — `MediaPicker` over image_picker (downscaled to `maxSide` px).

Native setup: iOS `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` in `Info.plist`.

Swap or remove:
1. Replace (or delete) the `ImagePickerMediaPicker` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/media/kit_media_picker_image_picker`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_media_picker_image_picker:
    path: ../../packages/media/kit_media_picker_image_picker
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
mediaPicker: ImagePickerMediaPicker(maxSide: 2048, quality: 85),
```

Rules:

- Images are downscaled to `maxSide` px.
