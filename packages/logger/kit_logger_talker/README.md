# kit_logger_talker

`TalkerAppLogger(talker)` — `AppLogger` over Talker. Re-exports `Talker` for `kit_debug_tools`.

Native setup: none.

Swap or remove:
1. Replace (or delete) the `TalkerAppLogger` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/logger/kit_logger_talker`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_logger_talker:
    path: ../../packages/logger/kit_logger_talker
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
final talker = Talker(settings: TalkerSettings(useConsoleLogs: kDebugMode));
final log = TalkerAppLogger(talker);  // AppContainer.logger; keep `talker` for kit_debug_tools
```

Rules:

- `Talker`/`TalkerSettings` are re-exported: no direct talker dependency needed.
- Elsewhere use `AppLogger`, not `Talker`.
