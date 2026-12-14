# kit_state

`RequestNotifier<T, P>`, `PaginatedListNotifier<T, P>`, `KeyedNotifier<T>` (ValueNotifiers with
sealed states), `Params` / `ListParams` / `ListData`, and `NotifierScope<N>` / `MultiScope` to hand
notifiers down the tree. Failures go to `kit_crash`; `RequestNotifier.analyticsEvent` goes to
`kit_analytics`. Replace the top-level `failureMessage` at startup to localize errors.

Native setup: none.

Remove: delete `packages/state/kit_state`, drop it from the root `workspace:` and
`apps/app/pubspec.yaml`, delete `apps/app/lib/demo/state_tile.dart` and its line in `demo_screen.dart`.
