# kit_firebase_init

`initFirebase(FirebaseEnv)` builds `FirebaseOptions` from dart-defines and returns false (without touching Firebase) when they are incomplete. No `google-services.json`, no `GoogleService-Info.plist`, no Gradle google-services plugin. Used by `kit_analytics_firebase`, `kit_crash_firebase`, `kit_push_fcm`.

Native setup: none for init. Values: Firebase console → Project settings → each app (Android, iOS).

Remove:
1. Delete `packages/firebase/kit_firebase_init`.
2. Drop `kit_firebase_init` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the three Firebase adapters first, then the `firebase` block in `buildAppContainer` and the `FIREBASE_*` keys in `AppEnv` and `env/example.json`. With all four packages gone, the Firebase SDK leaves the build.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
