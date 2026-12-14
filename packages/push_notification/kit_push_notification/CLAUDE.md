# kit_push_notification — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_push_notification:
    path: ../../packages/push_notification/kit_push_notification  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
push: wire(...HmsPushService...) ?? (firebase ? const FirebasePushService() : const NoopPushService()),  // HMS for AppGallery builds
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final p = await c.push.requestPermission();
if (p == PushPermission.granted) {
  final token = await c.push.token();  // send to your backend with c.push.provider (fcm / hms)
}
c.push.onTokenRefresh.listen(sendToBackend);
c.push.onNotificationTap.listen((data) => openFrom(data));
final launch = await c.push.initialNotification();  // app opened from a push
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `NoopPushService` when Firebase is not configured: code must handle a null token.
