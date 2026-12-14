# kit_share_plus

`SystemShareService()` — `ShareService` over share_plus.

Native setup: none. On iPad/macOS pass `origin` (the button rect), or the sheet has no anchor.

Swap or remove:
1. Replace (or delete) the `SystemShareService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/share/kit_share_plus`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_share_plus:
    path: ../../packages/share/kit_share_plus
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
share: kIsWeb ? const ClipboardShareService() : const SystemShareService(),
```

Rules:

- Keep `ClipboardShareService` for web.
