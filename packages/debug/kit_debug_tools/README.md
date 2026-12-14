# kit_debug_tools

`DebugButton(talker:)` — an app-bar button (debug builds only, unless `enabled: true`) that opens
Talker's log screen: everything `kit_logger`, `kit_http` (`LoggingInterceptor`), analytics and crash
reporting wrote.

Native setup: none.

Remove:
1. Delete `packages/debug/kit_debug_tools`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `DebugButton` in `apps/app/lib/demo/demo_screen.dart` (and the `talker` field in
   `app_container.dart` if nothing else uses it).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_debug_tools:
    path: ../../packages/debug/kit_debug_tools
```

Use:

```dart
AppBar(actions: [if (c.talker != null) DebugButton(talker: c.talker!)])
```

Rules:

- Visible in debug builds only unless `enabled: true`.
- Talker-specific: goes together with `kit_logger_talker`.
