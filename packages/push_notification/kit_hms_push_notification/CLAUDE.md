# kit_hms_push_notification — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_hms_push_notification:
    path: ../../packages/push_notification/kit_hms_push_notification  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
push: wire<PushService?>('HmsPushService', env.hmsPush && defaultTargetPlatform == TargetPlatform.android ? 'on' : '', HmsPushService.new, mobileOnly: true)
    ?? (firebase ? const FirebasePushService() : const NoopPushService()),
```

## Rules

- Switch: `HMS_PUSH` (`AppEnv.hmsPush`), meant for the AppGallery build only. Android only.
- Never call `Push.*` (huawei_push) outside this package: use `c.push`.
- `token()` waits up to `tokenTimeout` (10 s) for Push Kit's token stream; null without HMS Core or `agconnect-services.json`.
- `permission()` is always `granted` (Push Kit has no prompt); the Android 13 POST_NOTIFICATIONS prompt is the OS's.
- Payload parsing: `hmsPayload(event)`; unit-test changes to it.
