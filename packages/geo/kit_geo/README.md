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

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_geo:
    path: ../../packages/geo/kit_geo
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
geo: const GeolocatorGeoService(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final point = await c.geo.current();  // asks permission if undecided
if (point == null) {
  // no permission or location off: offer c.geo.openSettings()
} else {
  print('${point.latitude}, ${point.longitude}');
}
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `current()` returns null instead of throwing.
- Ask behind a user action, not on app start.
