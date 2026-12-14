# kit_review_in_app_review

`InAppStoreReview()` — `StoreReview` over in_app_review.

Native setup: none. On iOS the sheet appears only in TestFlight/App Store builds (the OS throttles it too).

Swap or remove:
1. Replace (or delete) the `InAppStoreReview` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/review/kit_review_in_app_review`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_review_in_app_review:
    path: ../../packages/review/kit_review_in_app_review
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
review: ReviewService(storage, store: const InAppStoreReview()),
```

Rules:

- iOS shows the sheet only in TestFlight / App Store builds.
