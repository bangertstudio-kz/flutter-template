# kit_analytics_facebook

`FacebookAnalytics()` for `kit_analytics`. iOS/Android only.

Native setup: the App ID and client token are native, not Dart. Replace the `TODO(template)` placeholders: iOS `FacebookAppID`, `FacebookClientToken`, `FacebookDisplayName` and the `fb<APP_ID>` URL scheme in `ios/Runner/Info.plist`; Android `facebook_app_id` / `facebook_client_token` in `android/app/src/main/res/values/strings.xml` and the two `com.facebook.sdk.*` `<meta-data>` entries in `AndroidManifest.xml`. When removing the package, delete those too.

Remove:
1. Delete `packages/analytics/kit_analytics_facebook`.
2. Drop `kit_analytics_facebook` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `facebookEnabled` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_analytics_facebook:
    path: ../../packages/analytics/kit_analytics_facebook
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
?wire('FacebookAnalytics', env.facebookEnabled ? 'on' : '', FacebookAnalytics.new, mobileOnly: true),
```

Rules:

- Switch: `FACEBOOK_ENABLED`. The App ID / client token are native (Info.plist, strings.xml), not Dart.
- Mobile-only.
- Never call it directly: use `c.analytics`.
