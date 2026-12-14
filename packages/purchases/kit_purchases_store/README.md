# kit_purchases_store

`StorePurchases({consumableIds})` for `kit_purchases`, straight on StoreKit / Google Play via
in_app_purchase. No server: `hasPremium()` only knows this session's purchases and restores, and
receipts are not validated. Fine for one-off unlocks; use `kit_purchases_apphud` or your backend for
subscriptions.

Native setup: products in App Store Connect / Play Console; iOS In-App Purchase capability.

Remove:
1. Delete `packages/purchases/kit_purchases_store`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` replace `StorePurchases()` with `const NoopPurchases()`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
