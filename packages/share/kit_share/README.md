# kit_share

`ShareService.forPlatform()`: `shareLink`, `shareText`, `shareFile` → `ShareOutcome`. `SystemShareService` (share_plus) on phones/desktop, `ClipboardShareService` on web.

Native setup: none. On iPad/macOS pass `origin` (the button rect), or the sheet has no anchor.

Remove:
1. Delete `packages/share/kit_share`.
2. Drop `kit_share` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `share` field in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/share_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
