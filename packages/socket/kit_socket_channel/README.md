# kit_socket_channel

`WebSocketService()` — `SocketService` over web_socket_channel (all platforms).

Native setup: none.

Swap or remove:
1. Replace (or delete) the `WebSocketService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/socket/kit_socket_channel`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_socket_channel:
    path: ../../packages/socket/kit_socket_channel
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
socket: const WebSocketService(),
```

Rules:

- web_socket_channel: all platforms.
