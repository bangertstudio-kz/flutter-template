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

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_purchases:
    path: ../../packages/purchases/kit_purchases
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
purchases: wire('ApphudPurchases', env.apphudKey, () => ApphudPurchases(apiKey: env.apphudKey), mobileOnly: true) ?? (isMobile ? StorePurchases() : const NoopPurchases()),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final products = await c.purchases.products(env.productIdSet);
switch (await c.purchases.buy(products.first.id)) {
  case PurchaseSuccess(): unlock();
  case PurchaseCancelled(): break;
  case PurchaseFailed(:final message): showError(message);
}
final premium = await c.purchases.hasPremium();
await c.purchases.restore();  // a 'Restore purchases' button (App Store requires it)
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `initialize()` runs at startup in `initServices` (stores need the listener from launch).
- Product ids come from `PRODUCT_IDS` (`AppEnv.productIdSet`).
