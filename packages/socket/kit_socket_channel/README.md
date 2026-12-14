# kit_socket_channel

web_socket_channel as the `SocketService` of `kit_socket`.

---

## Features 🚀

- **All platforms**, web included.
- **Fails early:** `connect` waits for the handshake.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_socket_channel:
    path: ../../packages/socket/kit_socket_channel
```

Install:

```bash
make get
```

It implements the interface from [`kit_socket`](../../socket/kit_socket), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
socket: const ChannelSocketService(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_socket`](../../socket/kit_socket). Nothing outside the container names this package.

---

## Removing

1. Replace (or delete) the `ChannelSocketService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/socket/kit_socket_channel`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
