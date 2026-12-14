# kit_review_in_app_review

in_app_review as the `StoreReview` of `kit_review`.

---

## Features 🚀

- **Native sheets:** App Store and Google Play in-app review.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_review_in_app_review:
    path: ../../packages/review/kit_review_in_app_review
```

Install:

```bash
make get
```

It implements the interface from [`kit_review`](../../review/kit_review), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
review: ReviewService(storage: storage, store: const InAppReviewStoreReview()),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_review`](../../review/kit_review). Nothing outside the container names this package.

---

## Platform setup

none. On iOS the sheet appears only in TestFlight/App Store builds (the OS throttles it too).

---

## Removing

1. Replace (or delete) the `InAppReviewStoreReview` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/review/kit_review_in_app_review`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
