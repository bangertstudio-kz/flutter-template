# kit_media_picker_image_picker — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_media_picker_image_picker:
    path: ../../packages/media/kit_media_picker_image_picker  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
mediaPicker: ImagePickerMediaPicker(maxSide: 2048, quality: 85),
```

## Rules

- Images are downscaled to `maxSide` px.
