# kit_purchases

In-app purchases and subscriptions behind one interface.

---

## Features 🚀

- **Clear results:** success, cancelled or failed, as a sealed type.
- **Restore and premium check** in one call each.
- **`NoopPurchasesService`:** for platforms without a store.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_purchases:
    path: ../../packages/purchases/kit_purchases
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
purchases: wire('ApphudPurchasesService', env.apphudKey, () => ApphudPurchasesService(apiKey: env.apphudKey), mobileOnly: true) ?? (isMobile ? StorePurchasesService() : const NoopPurchasesService()),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final products = await c.purchases.products(env.productIdSet);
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

---

## Platform setup

none here (see the providers).

---

## Removing

1. Delete `packages/purchases/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `purchases` field and its `optional('purchases', …)` in `main.dart`, and `APPHUD_KEY` /
   `PRODUCT_IDS` from `AppEnv` and `env/example.json`.
4. Delete `apps/app/lib/demo/purchases_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
