# kit_debug_map_route — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_debug_map_route:
    path: ../../packages/debug/kit_debug_map_route  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (debugOn) MapRouteDebugTool(DemoRoutes()),  // in debugTools
```

## Use

```dart
class DemoRoutes extends MRouteRegistry {
  final home = MRouteItem<void, DemoScreen>.page(category: 'demo', page: const DemoScreen());
  @override
  List<MRouteItem<dynamic, Widget>> get routes => [home];
  @override
  List<MRouteEdge> get edges => const [];
}
```

## Rules

- When you add a screen to the app, add an `MRouteItem` for it (and edges) to `apps/app/lib/demo/demo_routes.dart`.
- Screens needing arguments: give `createArguments` returning `MRouteGo(args)` (or null to cancel).
- map_route is built on `package:flutter/material`: it needs `flutterMaterialLocalizations` (kit_debug_tools) in the app.
