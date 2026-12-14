# kit_debug_tools

A debug menu that floats over the whole app: one tap shows the logs, the network calls, the screen map, whatever tools you plug in.

---

## Features 🚀

- **Always at hand:** a draggable bug button over every screen, clear of the notch and the home indicator.
- **Pluggable tools:** each row is a `DebugTool` from `kit_debug_<provider>` (Talker logs, Peek network, map_route).
- **Gone in release:** no tools, no button.
- **Third-party screens work:** `flutterMaterialLocalizations` lets screens built on `package:flutter/material` run inside a material_ui app.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_debug_tools:
    path: ../../packages/debug/kit_debug_tools
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it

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

### Step 2: Use it

Tap the bug button, pick a row. Drag the button anywhere if it covers something.

---

## Removing

1. Remove `debugTools` from `AppContainer` and `DebugOverlay` / `flutterMaterialLocalizations` from `main.dart`.
2. Delete `packages/debug/kit_debug_*`; drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then run `make get && make analyze`.
