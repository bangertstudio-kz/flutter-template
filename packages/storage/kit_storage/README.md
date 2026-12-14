# kit_storage

`KeyValueStorage` (string / bool by key) and `MockKeyValueStorage`.

Pure interface, no SDK. Providers: `kit_storage_shared_preferences`, `kit_storage_secure` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_storage_<name>` package implementing the interface.

Used by `kit_review`, `kit_theme_mode`, `kit_locale`.

Remove (only together with its providers):
1. Delete `packages/storage/kit_storage` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `storage` / `secureStorage` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
