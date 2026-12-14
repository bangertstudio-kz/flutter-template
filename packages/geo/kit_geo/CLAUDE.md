# kit_geo — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_geo:
    path: ../../packages/geo/kit_geo  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
geo: const GeolocatorGeoService(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final point = await c.geo.currentPosition();  // asks permission if undecided
if (point == null) {
  // no permission or location off: offer c.geo.openSettings()
} else {
  print('${point.latitude}, ${point.longitude}');
}
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `currentPosition()` returns null instead of throwing.
- Ask behind a user action, not on app start.
