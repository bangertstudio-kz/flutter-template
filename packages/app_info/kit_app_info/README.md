# kit_app_info

App name, version, build number and flavor in one call.

---

## Features 🚀

- **Ready label:** `1.2.0 (42) dev`.
- **Flavor:** from `--dart-define=FLAVOR`; missing or misspelled means prod in release builds, dev otherwise.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_app_info:
    path: ../../packages/app_info/kit_app_info
```

Install:

```bash
make get
```

---

## Usage

### Example

```dart
final info = await AppInfo.load();
Text(info.label);           // 1.2.0 (42) dev
if (AppFlavor.current == AppFlavor.dev) ...
```

---

## Removing

1. Delete `packages/app_info/kit_app_info`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Delete `apps/app/lib/demo/app_info_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
