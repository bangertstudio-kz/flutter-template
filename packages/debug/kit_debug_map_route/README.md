# kit_debug_map_route

The "Routes" row of the debug menu: every screen of the app as a list and a graph ([map_route](https://pub.dev/packages/map_route)), each one a tap away.

---

## Features 🚀

- **Open any screen directly:** with test arguments, no need to click through the app.
- **See the flows:** edges draw how screens lead to each other.
- **`map_route` re-exported:** declare the registry with `MRouteItem` / `MRouteEdge` without another import.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_debug_map_route:
    path: ../../packages/debug/kit_debug_map_route
```

Install:

```bash
make get
```

It is a tool for [`kit_debug_tools`](../kit_debug_tools), so add that one too.

---

## Usage

### Step 1: Connect it

```dart
if (debugOn) MapRouteDebugTool(DemoRoutes()),  // in debugTools
```

### Step 2: Use it

Declare every screen once in a registry (`apps/app/lib/demo/demo_routes.dart`):

```dart
class DemoRoutes extends MRouteRegistry {
  final home = MRouteItem<void, DemoScreen>.page(category: 'demo', page: const DemoScreen());
  final profile = MRouteItem<ProfileArgs, ProfileScreen>(
    category: 'profile',
    builder: (context, args) => ProfileScreen(args: args),
    createArguments: (context) async => MRouteGo(ProfileArgs(userId: '1')),
  );

  @override
  List<MRouteItem<dynamic, Widget>> get routes => [home, profile];

  @override
  List<MRouteEdge> get edges => [MRouteEdge(home, profile)];
}
```

Then "Routes" in the debug menu shows them as a list, a grouped list and a graph; tap one to open it.

---

## Removing

1. Remove its line from `debugTools` in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/debug/kit_debug_map_route`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then run `make get && make analyze`.
