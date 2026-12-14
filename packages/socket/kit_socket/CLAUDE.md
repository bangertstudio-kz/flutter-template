# kit_socket — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_socket:
    path: ../../packages/socket/kit_socket  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
socket: const ChannelSocketService(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final conn = await c.socket.connect(Uri.parse('wss://example.com/ws'));
final sub = conn.messages.listen((m) => ...);
conn.send('{"type":"ping"}');
// on dispose:
await sub.cancel();
await conn.close();
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `connect` throws when the handshake fails: catch it and retry with backoff in the feature.
- `messages` is single-subscription (listen once); `send` takes a `String` (text frame) or `List<int>` (binary).
- Tests: `MockSocketService()`; `connections.single.add(msg)` delivers, `.sent` records.
