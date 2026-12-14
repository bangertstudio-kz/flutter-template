# kit_media_picker

Pick photos from the gallery or take one with the camera, behind one interface.

---

## Features 🚀

- **Simple results:** a list (empty when cancelled) or a single photo (null when cancelled).
- **Portable files:** `XFile` works on every platform, web included.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_media_picker:
    path: ../../packages/media/kit_media_picker
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
mediaPicker: ImagePickerMediaPicker(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final photos = await c.mediaPicker.pickImages(limit: 5);  // [] when cancelled
final photo = await c.mediaPicker.takePhoto();          // null when cancelled
final bytes = await photos.first.readAsBytes();
// upload: HttpFile.bytes('photo', bytes, filename: photos.first.name)
```

---

## Removing

1. Delete `packages/media/kit_media_picker` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `mediaPicker` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
