# kit_purchases_store — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_purchases_store:
    path: ../../packages/purchases/kit_purchases_store  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
StorePurchasesService(consumableIds: {'coins_100'})
```

## Rules

- Everything not in `consumableIds` is bought as non-consumable / subscription.
- Validate receipts on your backend for anything valuable.
