# kit_share — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_share:
    path: ../../packages/share/kit_share  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
share: kIsWeb ? const ClipboardShareService() : const SharePlusShareService(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final box = context.findRenderObject() as RenderBox?;
final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
final outcome = await c.share.shareLink(Uri.parse('https://example.com/x'), origin: origin);
if (outcome == ShareOutcome.copied) showSnackBar('Link copied');
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Pass `origin` (the button rect) on iPad/macOS or the sheet has no anchor.
- Handle `ShareOutcome.copied` (show a "copied" message) and `unsupported`.
