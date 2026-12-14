# kit_purchases — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_purchases:
    path: ../../packages/purchases/kit_purchases  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
purchases: w.wire('ApphudPurchasesService', () => ApphudPurchasesService(apiKey: env.apphudKey), key: env.apphudKey, mobileOnly: true) ?? (isIos || isAndroid ? StorePurchasesService() : const NoopPurchasesService()),
```

## Use

```dart
final c = context.services;
final products = await c.purchases.products(c.productIds);
switch (await c.purchases.buy(products.first.id)) {
  case PurchaseSuccess(): unlock();
  case PurchaseCancelled(): break;
  case PurchaseFailed(:final message): showError(message);
}
final premium = await c.purchases.hasPremium();
// A 'Restore purchases' button (App Store requires it); ownership may arrive
// after restore() returns, so read hasPremium() afterwards.
if (!await c.purchases.restore()) showError('Restore failed');
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `initialize()` runs at startup in `AppContainerFactory` (stores need the listener from launch).
- Product ids come from `PRODUCT_IDS` (`c.productIds`).
