# kit_socket

WebSockets behind one interface: connect, listen, send, close.

---

## Features 🚀

- **No SDK inside:** providers live in `kit_socket_<provider>`.
- **Mock included:** `MockSocketService` lets a test push messages and read what was sent.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_socket:
    path: ../../packages/socket/kit_socket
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
socket: const ChannelSocketService(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final conn = await c.socket.connect(Uri.parse('wss://example.com/ws'));
final sub = conn.messages.listen((m) => ...);
conn.send('{"type":"ping"}');
// on dispose:
await sub.cancel();
await conn.close();
```

---

## Removing

1. Delete `packages/socket/kit_socket` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `socket` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
