# kit_media_picker

`MediaPicker`: `pickImages(max:)`, `takePhoto()` → `XFile` (cross_file, re-exported).

Pure interface, no SDK. Providers: `kit_media_picker_image_picker` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_media_picker_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/media/kit_media_picker` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `mediaPicker` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_media_picker:
    path: ../../packages/media/kit_media_picker
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
mediaPicker: ImagePickerMediaPicker(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final photos = await c.mediaPicker.pickImages(max: 5);  // [] when cancelled
final photo = await c.mediaPicker.takePhoto();          // null when cancelled
final bytes = await photos.first.readAsBytes();
// upload: HttpFile.bytes('photo', bytes, filename: photos.first.name)
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Files are `XFile` (cross_file), re-exported here: no image_picker import in features.
- Read bytes with `readAsBytes()` (works on web too), not `File(path)`.
