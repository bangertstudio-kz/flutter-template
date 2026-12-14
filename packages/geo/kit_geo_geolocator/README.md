# kit_geo_geolocator

`GeolocatorGeoService()` — `GeoService` over geolocator (its own permission API).

Native setup: iOS `NSLocationWhenInUseUsageDescription`; Android `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`; macOS the `com.apple.security.personal-information.location` entitlement.

Swap or remove:
1. Replace (or delete) the `GeolocatorGeoService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/geo/kit_geo_geolocator`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_geo_geolocator:
    path: ../../packages/geo/kit_geo_geolocator
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
geo: const GeolocatorGeoService(),
```

Rules:

- Add the platform permission strings (see Native setup) or the OS kills the request.
