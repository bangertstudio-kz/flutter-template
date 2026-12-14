# kit_review_in_app_review — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_review_in_app_review:
    path: ../../packages/review/kit_review_in_app_review  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
review: ReviewService(storage: storage, store: const InAppReviewStoreReview()),
```

## Rules

- iOS shows the sheet only in TestFlight / App Store builds.
