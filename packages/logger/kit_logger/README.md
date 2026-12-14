# kit_logger

`AppLogger` (debug / info / warning / error, optional `LogChannel`), `NoopAppLogger`, `MockAppLogger`.

Pure interface, no SDK. Providers: `kit_logger_talker` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_logger_<name>` package implementing the interface.

Almost every package logs through it: remove it last.

Remove (only together with its providers):
1. Delete `packages/logger/kit_logger` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `logger` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_logger:
    path: ../../packages/logger/kit_logger
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
logger: log  // an AppLogger from a provider package
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
c.logger.info('Loaded 3 items');
c.logger.error('Save failed', error: e, stackTrace: s);
const net = LogChannel('net', title: 'Network');
c.logger.debug('GET /me', channel: net);
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Never `print`/`debugPrint` in features: use `AppLogger`.
- Tests: `MockAppLogger().entries` (records of level, message, channel).
