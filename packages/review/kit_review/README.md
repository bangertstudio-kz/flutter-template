# kit_review

Asks for a store review at the right moment, and never too often.

---

## Features 🚀

- **Cooldown:** at most once per 7 days (configurable), remembered across launches.
- **Store page link:** for a "Rate us" row.
- **Provider-free:** the store sheet comes from `kit_review_<provider>`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_review:
    path: ../../packages/review/kit_review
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
review: ReviewService(storage: storage, store: const InAppReviewStoreReview()),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.review.maybeAsk();       // after a happy moment; at most once per cooldown
await c.review.openStore(appStoreId: '123'); // a 'Rate us' row
```

---

## Removing

1. Delete `packages/review/kit_review` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `review` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
