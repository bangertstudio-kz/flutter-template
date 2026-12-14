# kit_purchases

`PurchasesService`: `products(ids)` → `Product` (id, title, description, localized price),
`buy(id)` → `PurchaseSuccess | PurchaseCancelled | PurchaseFailed`, `restore()`, `hasPremium()`;
plus `NoopPurchases`. Providers: `kit_purchases_store` (StoreKit / Play directly) and
`kit_purchases_apphud` (server-validated). The container picks Apphud when `APPHUD_KEY` is set,
the store otherwise, Noop off-mobile.

Native setup: none here (see the providers).

Remove (only with both providers):
1. Delete `packages/purchases/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `purchases` field and its `optional('purchases', …)` in `main.dart`, and `APPHUD_KEY` /
   `PRODUCT_IDS` from `AppEnv` and `env/example.json`.
4. Delete `apps/app/lib/demo/purchases_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
