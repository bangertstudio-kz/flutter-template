# kit_state

`RequestNotifier<T, P>`, `PaginatedListNotifier<T, P>`, `KeyedNotifier<T>` (ValueNotifiers with
sealed states), `Params` / `ListParams` / `ListData`, and `NotifierScope<N>` / `MultiScope` to hand
notifiers down the tree. Failures go to `kit_crash`; `RequestNotifier.analyticsEvent` goes to
`kit_analytics`. Replace the top-level `failureMessage` at startup to localize errors.

Native setup: none.

Remove: delete `packages/state/kit_state`, drop it from the root `workspace:` and
`apps/app/pubspec.yaml`, delete `apps/app/lib/demo/state_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_state:
    path: ../../packages/state/kit_state
```

Use:

```dart
class ItemsNotifier extends RequestNotifier<List<Item>, Null> {
  ItemsNotifier(this._http, {super.analytics, super.crash});
  final AppHttpClient _http;
  @override
  Future<List<Item>> fetch(Null _) async =>
      [for (final j in (await _http.get<List<Object?>>('/items')).data!) Item.fromJson(j as Map<String, Object?>)];
}
// provide:   NotifierScope<ItemsNotifier>(controller: ItemsNotifier(c.http)..request(null), child: ...)
// watch:     final state = NotifierScope.of<ItemsNotifier>(context).value;
// one-shot:  NotifierScope.read<ItemsNotifier>(context).request(null);
// render:    switch (state) { RequestSuccess(:final data) => ..., RequestError(:final message) => ..., _ => loader }
```

Rules:

- Pagination: extend `PaginatedListNotifier<T, P>` and implement `fetchPage(ListParams<P>)` returning `ListData(items:, hasNextPage:)`; call `loadMore()` near the end of the list.
- Per-id data: `KeyedNotifier<T>` with `fetch(id)`, `statusOf(id)`.
- Several scopes at once: `MultiScope(wrappers: [...], child: ...)`.
- Localize error text by replacing the top-level `failureMessage` function at startup.
