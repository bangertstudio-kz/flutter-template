# kit_geo_geolocator

`GeolocatorGeoService()` — `GeoService` over geolocator (its own permission API).

Native setup: iOS `NSLocationWhenInUseUsageDescription`; Android `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`; macOS the `com.apple.security.personal-information.location` entitlement.

Swap or remove:
1. Replace (or delete) the `GeolocatorGeoService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/geo/kit_geo_geolocator`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
