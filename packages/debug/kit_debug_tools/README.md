# kit_debug_tools

A debug-only button that opens the Talker log screen.

---

## Features 🚀

- **Every log in one place:** HTTP, analytics, crashes, your own logs.
- **Hidden in release builds.**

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

### Example

```dart
AppBar(actions: [if (c.talker != null) DebugButton(talker: c.talker!)])
```

---

## Removing

1. Delete `packages/debug/kit_debug_tools`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `DebugButton` in `apps/app/lib/demo/demo_screen.dart` (and the `talker` field in
   `app_container.dart` if nothing else uses it).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
