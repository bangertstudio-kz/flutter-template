# kit_share

`ShareService`: `shareLink`, `shareText`, `shareFile` → `ShareOutcome`; `ClipboardShareService` (copies; for web).

Pure interface, no SDK. Providers: `kit_share_plus` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_share_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/share/kit_share` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `share` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
