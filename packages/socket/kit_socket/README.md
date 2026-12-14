# kit_socket

`SocketService.connect(Uri)` → `SocketConnection` (`messages`, `send`, `close`) and `MockSocketService`.

Pure interface, no SDK. Providers: `kit_socket_channel` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_socket_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/socket/kit_socket` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `socket` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_socket:
    path: ../../packages/socket/kit_socket
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
socket: const WebSocketService(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final conn = await c.socket.connect(Uri.parse('wss://example.com/ws'));
final sub = conn.messages.listen((m) => ...);
conn.send('{"type":"ping"}');
// on dispose:
await sub.cancel();
await conn.close();
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `connect` throws when the handshake fails: catch it and retry with backoff in the feature.
- Tests: `MockSocketService()`; `connections.single.add(msg)` delivers, `.sent` records.
