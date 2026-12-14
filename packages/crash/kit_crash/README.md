# kit_crash

`BaseCrash` interface plus `MultiCrash` (fan-out; a failing provider is logged and skipped),
`NoopCrash`, `LoggerCrash` and `MockCrash`. Providers: `kit_crash_appmetrica`, `kit_crash_sentry`,
`kit_crash_firebase`.

Native setup: none.

Remove (only together with every kit_crash_* package and `kit_state`, which reports through it):
1. Delete `packages/crash/`.
2. Drop the packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `crash` field and its wiring in `apps/app/lib/di/app_container.dart`, and the
   `crash.record` calls in `apps/app/lib/main.dart`.
4. Delete `apps/app/lib/demo/crash_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_crash:
    path: ../../packages/crash/kit_crash
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
crash: MultiCrash([LoggerCrash(log), ?wire(...), ...], logger: log)
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
try {
  await risky();
} catch (e, s) {
  c.crash.record(e, s, {'screen': 'checkout'});
}
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `main.dart` already routes zone errors, `FlutterError.onError` and `PlatformDispatcher.onError` to `crash.record`: record only errors you catch yourself.
- `record` may be async; do not await it in hot paths. `MultiCrash` swallows sync and async child failures.
- Tests: `MockCrash().errors`.
