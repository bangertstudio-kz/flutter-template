# kit_app_info

`AppInfo.load()` (name, package, version, build, flavor; `label` like `1.2.0 (42) dev`) over
package_info_plus, and `AppFlavor.current` from `--dart-define=FLAVOR=dev|prod` (dev by default).

Native setup: none.

Remove:
1. Delete `packages/app_info/kit_app_info`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Delete `apps/app/lib/demo/app_info_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_app_info:
    path: ../../packages/app_info/kit_app_info
```

Use:

```dart
final info = await AppInfo.load();
Text(info.label);           // 1.2.0 (42) dev
if (AppFlavor.current == AppFlavor.dev) ...
```

Rules:

- Flavor comes from `--dart-define=FLAVOR=dev|prod` (dev by default).
