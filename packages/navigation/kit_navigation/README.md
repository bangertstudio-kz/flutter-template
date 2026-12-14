# kit_navigation

Router-agnostic navigation helpers: features open screens without knowing the router.

---

## Features 🚀

- **`LocationsScope`:** a feature asks for its own "places I can open" interface.
- **`appLink`:** shareable links.
- **`NotFoundScreen`.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_navigation:
    path: ../../packages/navigation/kit_navigation
```

Install:

```bash
make get
```

---

## Usage

### Example

```dart
abstract interface class ProfileLocations { void openSettings(); }   // in the feature
// app implements it with its router and provides it:
LocationsScope<ProfileLocations>(locations: AppProfileLocations(router), child: ...)
// feature:
LocationsScope.of<ProfileLocations>(context).openSettings();
```

---

## Platform setup

deep links (Associated Domains / intent filters) belong to your router setup.

---

## Removing

1. Delete `packages/navigation/kit_navigation`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
