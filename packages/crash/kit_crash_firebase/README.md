# kit_crash_firebase

`FirebaseCrash()` for `kit_crash`. Wired only when `initFirebase` returned true.

Native setup: none for reporting; for symbolicated native crashes add the Crashlytics Gradle plugin / Xcode run script in your app.

Remove:
1. Delete `packages/crash/kit_crash_firebase`.
2. Drop `kit_crash_firebase` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `if (firebase) FirebaseCrash()` line in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_crash_firebase:
    path: ../../packages/crash/kit_crash_firebase
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
if (firebase) FirebaseCrash(),  // inside MultiCrash([...])
```

Rules:

- Only when Firebase initialized (kit_firebase_init).
- Never call it directly: use `c.crash`.
