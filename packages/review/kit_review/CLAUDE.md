# kit_review — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_review:
    path: ../../packages/review/kit_review  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
review: ReviewService(storage: storage, store: const InAppReviewStoreReview()),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.review.maybeAsk();       // after a happy moment; at most once per cooldown
await c.review.openStore(appStoreId: '123'); // a 'Rate us' row
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Never call it on app start or after an error.
- Tests: a fake `StoreReview` plus `MockKeyValueStorage`, and `now:` to move the clock.
