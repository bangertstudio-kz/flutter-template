# kit_media_picker_image_picker

image_picker as the `MediaPicker` of `kit_media_picker`.

---

## Features 🚀

- **Downscaled:** to `maxSide` px with `quality` JPEG compression, so uploads stay small.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_media_picker_image_picker:
    path: ../../packages/media/kit_media_picker_image_picker
```

Install:

```bash
make get
```

It implements the interface from [`kit_media_picker`](../../media/kit_media_picker), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
mediaPicker: ImagePickerMediaPicker(maxSide: 2048, quality: 85),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_media_picker`](../../media/kit_media_picker). Nothing outside the container names this package.

---

## Platform setup

iOS `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` in `Info.plist`.

---

## Removing

1. Replace (or delete) the `ImagePickerMediaPicker` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/media/kit_media_picker_image_picker`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
