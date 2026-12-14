# kit_geo

`GeoService`: `requestPermission()`, `current()` → `GeoPoint?` (`(latitude, longitude)`), `openSettings()`, over geolocator.

Native setup: iOS `NSLocationWhenInUseUsageDescription`; Android `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`; macOS needs the `com.apple.security.personal-information.location` entitlement.

Remove:
1. Delete `packages/geo/kit_geo`.
2. Drop `kit_geo` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `geo` field in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/geo_tile.dart` and its line in `demo_screen.dart`.
5. Delete the location usage string and permissions.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
