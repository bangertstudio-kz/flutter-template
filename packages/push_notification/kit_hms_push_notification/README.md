# kit_hms_push_notification

Huawei Push Kit as the `PushService` of `kit_push_notification`: push notifications on Huawei phones that have no Google services (AppGallery builds).

---

## Features 🚀

- **Same interface as FCM:** the app code for tokens, taps and launch payloads does not change.
- **Tagged tokens:** `provider` is `PushProvider.hms`, so the backend knows to deliver through Push Kit.
- **Flat payloads:** a tapped notification's `extras` and the message's JSON `data` come as one `Map<String, String>`.
- **Switch per build:** `HMS_PUSH=true` in the AppGallery env, FCM everywhere else.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_hms_push_notification:
    path: ../../packages/push_notification/kit_hms_push_notification
```

Install:

```bash
make get
```

It implements the interface from [`kit_push_notification`](../kit_push_notification), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
push: wire<PushService?>(
      'HmsPushService',
      env.hmsPush && defaultTargetPlatform == TargetPlatform.android ? 'on' : '',
      HmsPushService.new,
      mobileOnly: true,
    ) ??
    (firebase ? const FirebasePushService() : const NoopPushService()),
```

### Step 2: Turn it on for the AppGallery build

```json
{ "HMS_PUSH": true }
```

### Step 3: Use it through the interface

Call it as `c.push` through the interface: see the usage in [`kit_push_notification`](../kit_push_notification). Send `c.push.provider` to the backend with the token.

---

## Platform setup

Android only. In AppGallery Connect enable Push Kit for the app, then:

- put `agconnect-services.json` in `android/app/`;
- add the Huawei Maven repo `https://developer.huawei.com/repo/` to `android/build.gradle.kts` / `settings.gradle.kts` and the `com.huawei.agconnect:agcp` Gradle plugin;
- add the SHA-256 fingerprint of the signing key in AppGallery Connect.

Push Kit has no permission prompt: on Android 13+ ask `POST_NOTIFICATIONS` through the OS (`kit_notifications_local` does it).

---

## Removing

1. In `apps/app/lib/di/app_container.dart` replace the `push:` lines with `firebase ? const FirebasePushService() : const NoopPushService()`, and remove `hmsPush` from `AppEnv` and `HMS_PUSH` from `env/example.json`.
2. Delete `packages/push_notification/kit_hms_push_notification`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
