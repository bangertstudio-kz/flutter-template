# kit_geo_geolocator — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_geo_geolocator:
    path: ../../packages/geo/kit_geo_geolocator  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
geo: const GeolocatorGeoService(),
```

## Rules

- Add the platform permission strings (see Native setup) or the OS kills the request.
