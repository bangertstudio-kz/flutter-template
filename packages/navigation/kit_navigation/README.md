# kit_navigation

Router-agnostic helpers (from attractor): `LocationsScope<T>` hands a feature its "places I can open"
interface, implemented by the app with whatever router it uses (go_router, Navigator 2…), so features
never import the router or each other; `appLink(location, webAppUrl:)` for shareable links;
`NotFoundScreen(onHome:)`.

Native setup: deep links (Associated Domains / intent filters) belong to your router setup.

Remove:
1. Delete `packages/navigation/kit_navigation`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_navigation:
    path: ../../packages/navigation/kit_navigation
```

Use:

```dart
abstract interface class ProfileLocations { void openSettings(); }   // in the feature
// app implements it with its router and provides it:
LocationsScope<ProfileLocations>(locations: AppProfileLocations(router), child: ...)
// feature:
LocationsScope.of<ProfileLocations>(context).openSettings();
```

Rules:

- Features never import the router or another feature: they get a `*Locations` interface through `LocationsScope`.
