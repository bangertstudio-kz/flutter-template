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

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_share:
    path: ../../packages/share/kit_share
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
share: kIsWeb ? const ClipboardShareService() : const SystemShareService(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final box = context.findRenderObject() as RenderBox?;
final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
final outcome = await c.share.shareLink(Uri.parse('https://example.com/x'), origin: origin);
if (outcome == ShareOutcome.copied) showSnackBar('Link copied');
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Pass `origin` (the button rect) on iPad/macOS or the sheet has no anchor.
- Handle `ShareOutcome.copied` (show a "copied" message) and `unsupported`.
