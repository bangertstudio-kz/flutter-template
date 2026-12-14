# kit_geo

Location permission and the current position behind one interface.

---

## Features 🚀

- **One call:** `currentPosition()` asks permission if needed and returns a point or null.
- **Settings link:** for a permission denied for good.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_geo:
    path: ../../packages/geo/kit_geo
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
geo: const GeolocatorGeoService(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final point = await c.geo.currentPosition();  // asks permission if undecided
if (point == null) {
  // no permission or location off: offer c.geo.openSettings()
} else {
  print('${point.latitude}, ${point.longitude}');
}
```

---

## Removing

1. Delete `packages/geo/kit_geo` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `geo` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
