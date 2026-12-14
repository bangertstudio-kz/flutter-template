# kit_geo

`GeoService`: `requestPermission()`, `current()` → `GeoPoint?` (`(latitude, longitude)`), `openSettings()`.

Pure interface, no SDK. Providers: `kit_geo_geolocator` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_geo_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/geo/kit_geo` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `geo` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
