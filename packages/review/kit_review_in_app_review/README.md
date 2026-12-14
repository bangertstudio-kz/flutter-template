# kit_review_in_app_review

`InAppStoreReview()` — `StoreReview` over in_app_review.

Native setup: none. On iOS the sheet appears only in TestFlight/App Store builds (the OS throttles it too).

Swap or remove:
1. Replace (or delete) the `InAppStoreReview` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/review/kit_review_in_app_review`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
