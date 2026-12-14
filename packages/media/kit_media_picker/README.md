# kit_media_picker

`MediaPicker`: `pickImages(max:)`, `takePhoto()` → `XFile`, downscaled to `maxSide` px, over image_picker. A custom in-app gallery (photo_manager) is app UI and is not part of the template.

Native setup: iOS `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` in `Info.plist`.

Remove:
1. Delete `packages/media/kit_media_picker`.
2. Drop `kit_media_picker` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `mediaPicker` field in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/media_tile.dart` and its line in `demo_screen.dart`.
5. Delete the two usage strings.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
