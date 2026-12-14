# kit_share_plus

share_plus as the `ShareService` of `kit_share`.

---

## Features 🚀

- **System share sheet** on phones and desktop.
- **Files from memory:** no temp files to manage.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_share_plus:
    path: ../../packages/share/kit_share_plus
```

Install:

```bash
make get
```

It implements the interface from [`kit_share`](../../share/kit_share), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
share: kIsWeb ? const ClipboardShareService() : const SharePlusShareService(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_share`](../../share/kit_share). Nothing outside the container names this package.

---

## Platform setup

none. On iPad/macOS pass `origin` (the button rect), or the sheet has no anchor.

---

## Removing

1. Replace (or delete) the `SharePlusShareService` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/share/kit_share_plus`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
