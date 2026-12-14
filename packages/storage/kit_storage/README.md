# kit_storage

`KeyValueStorage` (string/bool by key) with `SharedKeyValueStorage` (shared_preferences),
`SecureKeyValueStorage` (Keychain/Keystore) and `MockKeyValueStorage`.

Native setup: none on iOS/Android. macOS uses the login keychain (no entitlement needed).

Used by: `kit_review`, `kit_theme_mode`, `kit_locale`. Remove those first, or give them another storage.

Remove:
1. Delete `packages/storage/kit_storage`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `storage` / `secureStorage` lines in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
