# kit_logger — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_logger:
    path: ../../packages/logger/kit_logger  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
logger: log  // a Logger from a provider package
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
c.logger.info('Loaded 3 items');
c.logger.error('Save failed', error: e, stackTrace: s);
const net = LogChannel('net', title: 'Network');
c.logger.debug('GET /me', channel: net);
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Never `print`/`debugPrint` in features: use `Logger`.
- Tests: `MockLogger().entries` (records of `LogLevel` level, message, channel key, error).
