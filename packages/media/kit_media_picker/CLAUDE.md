# kit_media_picker — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_media_picker:
    path: ../../packages/media/kit_media_picker  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
mediaPicker: ImagePickerMediaPicker(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final photos = await c.mediaPicker.pickImages(limit: 5);  // [] when cancelled
final photo = await c.mediaPicker.takePhoto();          // null when cancelled
final bytes = await photos.first.readAsBytes();
// upload: HttpFile.bytes('photo', bytes, filename: photos.first.name)
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Files are `XFile` (cross_file), re-exported here: no image_picker import in features.
- Read bytes with `readAsBytes()` (works on web too), not `File(path)`.
