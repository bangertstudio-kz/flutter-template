# kit_analytics_facebook

Facebook App Events for `kit_analytics`.

---

## Features 🚀

- **Drop-in provider:** one line in the `MultiAnalytics` list.
- **Switchable:** `FACEBOOK_ENABLED` turns it on.
- **Mobile only.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_analytics_facebook:
    path: ../../packages/analytics/kit_analytics_facebook
```

Install:

```bash
make get
```

It implements the interface from [`kit_analytics`](../../analytics/kit_analytics), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
?wire('FacebookAnalytics', env.facebookEnabled ? 'on' : '', FacebookAnalytics.new, mobileOnly: true),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_analytics`](../../analytics/kit_analytics). Nothing outside the container names this package.

---

## Platform setup

The App ID and client token are native, not Dart. Replace the `TODO(template)` placeholders: iOS `FacebookAppID`, `FacebookClientToken`, `FacebookDisplayName` and the `fb<APP_ID>` URL scheme in `ios/Runner/Info.plist`; Android `facebook_app_id` / `facebook_client_token` in `android/app/src/main/res/values/strings.xml` and the two `com.facebook.sdk.*` `<meta-data>` entries in `AndroidManifest.xml`. When removing the package, delete those too.

Automatic app events (installs, launches) are on by default in the Facebook SDK. To turn them off, set `FacebookAutoLogAppEventsEnabled` to false in `Info.plist` and `com.facebook.sdk.AutoLogAppEventsEnabled` to false in `AndroidManifest.xml`; the package does not change them.

---

## Removing

1. Delete `packages/analytics/kit_analytics_facebook`.
2. Drop `kit_analytics_facebook` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `facebookEnabled` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
