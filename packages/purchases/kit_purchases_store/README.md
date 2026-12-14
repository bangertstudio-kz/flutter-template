# kit_purchases_store

App Store / Google Play (in_app_purchase) as the `PurchasesService` of `kit_purchases`.

---

## Features 🚀

- **No backend needed to start.**
- **Consumables:** list them in `consumableIds`; everything else is non-consumable or a subscription.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_purchases_store:
    path: ../../packages/purchases/kit_purchases_store
```

Install:

```bash
make get
```

It implements the interface from [`kit_purchases`](../../purchases/kit_purchases), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
StorePurchasesService(consumableIds: {"coins_100"})
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_purchases`](../../purchases/kit_purchases). Nothing outside the container names this package.

---

## Platform setup

products in App Store Connect / Play Console; iOS In-App Purchase capability.

---

## Removing

1. Delete `packages/purchases/kit_purchases_store`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` replace `StorePurchasesService()` with `const NoopPurchasesService()`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
