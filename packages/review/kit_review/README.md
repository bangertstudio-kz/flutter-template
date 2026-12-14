# kit_review

`ReviewService(storage, store:)`: `maybeAsk()` shows the store review sheet at most once per `cooldown` (7 days by default); `canAsk()`, `openStore()`. `StoreReview` is the provider interface.

Pure interface, no SDK. Providers: `kit_review_in_app_review` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_review_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/review/kit_review` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `review` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_review:
    path: ../../packages/review/kit_review
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
review: ReviewService(storage, store: const InAppStoreReview()),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.review.maybeAsk();       // after a happy moment; at most once per cooldown
await c.review.openStore(appStoreId: '123'); // a 'Rate us' row
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Never call it on app start or after an error.
- Tests: a fake `StoreReview` plus `MockKeyValueStorage`, and `now:` to move the clock.
