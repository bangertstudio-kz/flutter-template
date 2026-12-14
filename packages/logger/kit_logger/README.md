# kit_logger

Logging behind one interface: `debug`, `info`, `warning`, `error`, with optional channels a log viewer can filter.

---

## Features 🚀

- **No SDK inside:** pure Dart. The logger itself comes from `kit_logger_<provider>`.
- **Channels:** group entries (network, navigation...) with `LogChannel`.
- **Built-ins:** `NoopAppLogger`, and `MockAppLogger` that records entries for tests.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_logger:
    path: ../../packages/logger/kit_logger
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
logger: log  // an AppLogger from a provider package
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
c.logger.info('Loaded 3 items');
c.logger.error('Save failed', error: e, stackTrace: s);
const net = LogChannel('net', title: 'Network');
c.logger.debug('GET /me', channel: net);
```

---

## Removing

Almost every package logs through `kit_logger`: remove it last.

1. Delete `packages/logger/kit_logger` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `logger` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
