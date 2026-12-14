# kit_socket_channel — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_socket_channel:
    path: ../../packages/socket/kit_socket_channel  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
socket: const ChannelSocketService(),
```

## Rules

- web_socket_channel: all platforms.
