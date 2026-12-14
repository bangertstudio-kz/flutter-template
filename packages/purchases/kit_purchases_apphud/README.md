# kit_purchases_apphud

`ApphudPurchases(apiKey:, userId:)` for `kit_purchases`: Apphud validates receipts and answers
`hasPremium()`. iOS/Android only. Wired when `APPHUD_KEY` is set.

Native setup: products and the App Store / Play keys in the Apphud dashboard; iOS In-App Purchase capability.

Remove:
1. Delete `packages/purchases/kit_purchases_apphud`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` remove the `wire('ApphudPurchases', …) ??` part, and
   `APPHUD_KEY` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
