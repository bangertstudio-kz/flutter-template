# kit_purchases_apphud — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_purchases_apphud:
    path: ../../packages/purchases/kit_purchases_apphud  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
w.wire('ApphudPurchasesService', () => ApphudPurchasesService(apiKey: env.apphudKey), key: env.apphudKey, mobileOnly: true)
```

## Rules

- Key: `APPHUD_KEY`; mobile-only. `hasPremium()` is Apphud's premium access.
