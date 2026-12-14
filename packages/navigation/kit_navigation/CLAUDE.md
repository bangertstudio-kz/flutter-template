# kit_navigation — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_navigation:
    path: ../../packages/navigation/kit_navigation  # from apps/app
```

## Use

```dart
abstract interface class ProfileLocations { void openSettings(); }   // in the feature
// app implements it with its router and provides it:
LocationsScope<ProfileLocations>(locations: AppProfileLocations(router), child: ...)
// feature:
LocationsScope.of<ProfileLocations>(context).openSettings();
```

## Rules

- Features never import the router or another feature: they get a `*Locations` interface through `LocationsScope`.
