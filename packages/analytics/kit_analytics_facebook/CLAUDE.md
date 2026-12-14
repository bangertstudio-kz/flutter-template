# kit_analytics_facebook — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics_facebook:
    path: ../../packages/analytics/kit_analytics_facebook  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?wire('FacebookAnalytics', env.facebookEnabled ? 'on' : '', FacebookAnalytics.new, mobileOnly: true),
```

## Rules

- Switch: `FACEBOOK_ENABLED`. The App ID / client token are native (Info.plist, strings.xml), not Dart.
- Mobile-only.
- Automatic app events follow the native `AutoLogAppEventsEnabled` flag; the package does not set it.
- Never call it directly: use `c.analytics`.
