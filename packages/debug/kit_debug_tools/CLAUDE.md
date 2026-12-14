# kit_debug_tools — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_debug_tools:
    path: ../../packages/debug/kit_debug_tools  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
// app_container.dart
debugTools: [
  if (debugOn && logger == null) TalkerDebugTool(talker),
  if (peek != null) PeekDebugTool(peek),
  if (debugOn) MapRouteDebugTool(DemoRoutes()),
],

// main.dart, MaterialApp:
navigatorKey: App.navigatorKey,
localizationsDelegates: [...AppLocalizations.localizationsDelegates, ...flutterMaterialLocalizations],
builder: (context, child) => DebugOverlay(tools: c.debugTools, navigatorKey: App.navigatorKey, child: child!),
```

## Use

```dart
class MyTool implements DebugTool {
  @override IconData get icon => Icons.storage;
  @override String get title => 'Storage';
  @override String? get subtitle => 'shared_preferences';
  @override Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StorageScreen()));
}
```

## Rules

- A new tool = a package `kit_debug_<name>` with a class implementing `DebugTool`, added to `debugTools` in the container.
- Tools are added only when `debugOn` (debug build or dev flavor): never ship them in prod.
- Any screen from a pub package built on `package:flutter/material` needs `flutterMaterialLocalizations` in `MaterialApp.localizationsDelegates` (material_ui is a fork with its own classes), or it fails with "No MaterialLocalizations found".
- `DebugOverlay` goes in `MaterialApp.builder` with the same `navigatorKey` as the `MaterialApp`.
