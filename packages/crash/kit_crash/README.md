# kit_crash

Crash and error reporting behind one interface: record an error once, every connected reporter gets it.

---

## Features 🚀

- **One call, every reporter:** `MultiCrashReporter` fans out to Sentry, Crashlytics, AppMetrica...
- **Failure isolation:** a reporter failing (sync or async) is logged, never rethrown, so no error loops.
- **Global hooks ready:** the app routes uncaught errors here.
- **Built-ins:** `LoggerCrashReporter`, `NoopCrashReporter`, `MockCrashReporter` for tests.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_crash:
    path: ../../packages/crash/kit_crash
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
crash: MultiCrashReporter([LoggerCrashReporter(log), ?w.wire(...), ...], logger: log),
```

### Step 2: Use it

```dart
final c = context.services;
try {
  await risky();
} catch (e, s) {
  c.crash.record(e, s, params: {'screen': 'checkout'});  // fatal: true only for uncaught errors
}
```

---

## Removing

1. Delete `packages/crash/`.
2. Drop the packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `crash` field and its wiring in `apps/app/lib/di/app_container.dart`, and the
   `crash.record` calls in `apps/app/lib/main.dart`.
4. Delete `apps/app/lib/demo/crash_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
