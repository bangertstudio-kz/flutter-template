# kit_geo_geolocator

geolocator as the `GeoService` of `kit_geo`.

---

## Features 🚀

- **Its own permission API:** no permission_handler needed.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_geo_geolocator:
    path: ../../packages/geo/kit_geo_geolocator
```

Install:

```bash
make get
```

It implements the interface from [`kit_geo`](../../geo/kit_geo), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
geo: const GeolocatorGeoService(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_geo`](../../geo/kit_geo). Nothing outside the container names this package.

---

## Platform setup

iOS `NSLocationWhenInUseUsageDescription`; Android `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`; macOS the `com.apple.security.personal-information.location` entitlement.

---

## Removing

1. Replace (or delete) the `GeolocatorGeoService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/geo/kit_geo_geolocator`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
