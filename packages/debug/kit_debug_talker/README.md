# kit_debug_talker

The "Logs" row of the debug menu: Talker's log screen.

---

## Features 🚀

- **Everything the app wrote:** HTTP (via `LoggingInterceptor`), analytics, crashes, your own lines.
- **Filter, search, share** the log.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_debug_talker:
    path: ../../packages/debug/kit_debug_talker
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
if (debugOn && talker != null) TalkerDebugTool(talker),  // in debugTools
```

---

## Removing

1. Remove its line from `debugTools` in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/debug/kit_debug_talker`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then run `make get && make analyze`.
