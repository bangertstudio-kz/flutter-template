# kit_share

Share links, text and files through one interface.

---

## Features 🚀

- **Tells you what happened:** shared, copied to the clipboard, or unsupported.
- **Web fallback included:** `ClipboardShareService`.
- **Providers:** `kit_share_<provider>`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_share:
    path: ../../packages/share/kit_share
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
share: kIsWeb ? const ClipboardShareService() : const SharePlusShareService(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final box = context.findRenderObject() as RenderBox?;
final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
final outcome = await c.share.shareLink(Uri.parse('https://example.com/x'), origin: origin);
if (outcome == ShareOutcome.copied) showSnackBar('Link copied');
```

---

## Removing

1. Delete `packages/share/kit_share` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `share` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
