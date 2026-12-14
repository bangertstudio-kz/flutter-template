# kit_purchases_apphud

Apphud as the `PurchasesService` of `kit_purchases`.

---

## Features 🚀

- **Server-side receipts and premium status** by Apphud.
- **Mobile only.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_purchases_apphud:
    path: ../../packages/purchases/kit_purchases_apphud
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
w.wire('ApphudPurchasesService', () => ApphudPurchasesService(apiKey: env.apphudKey), key: env.apphudKey, mobileOnly: true)
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_purchases`](../../purchases/kit_purchases). Nothing outside the container names this package.

---

## Platform setup

products and the App Store / Play keys in the Apphud dashboard; iOS In-App Purchase capability.

---

## Removing

1. Delete `packages/purchases/kit_purchases_apphud`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` remove the `w.wire('ApphudPurchasesService', …) ??` part, and
   `APPHUD_KEY` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
