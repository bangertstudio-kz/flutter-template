# kit_state — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_state:
    path: ../../packages/state/kit_state  # from apps/app
```

## Use

```dart
class ItemsNotifier extends RequestNotifier<List<Item>, Null> {
  ItemsNotifier(this._http, {super.analytics, super.crash});
  final AppHttpClient _http;
  @override
  Future<List<Item>> fetch(Null _) async =>
      [for (final j in (await _http.get<List<Object?>>('/items')).data!) Item.fromJson(j as Map<String, Object?>)];
}
// provide:   NotifierScope<ItemsNotifier>(notifier: ItemsNotifier(c.http)..request(null), child: ...)
// watch:     final state = NotifierScope.of<ItemsNotifier>(context).value;
// one-shot:  NotifierScope.read<ItemsNotifier>(context).request(null);
// render:    switch (state) { RequestSuccess(:final data) => ..., RequestError(:final message) => ..., _ => loader }
```

## Rules

- Pagination: extend `PaginatedListNotifier<T, P>` and implement `fetchPage(ListParams<P>)` returning `ListData(items:, hasNextPage:)`; call `loadMore()` near the end of the list.
- Per-id data: `KeyedNotifier<T>` with `fetch(id)`, `statusOf(id)`.
- Several scopes at once: `MultiScope(wrappers: [...], child: ...)`.
- `request` / `refresh`: the latest call wins; a slower earlier result is dropped. `request` with the same params (`==`) while one is in flight joins it (a double tap sends once): give `P` value equality (records do). A failure is never thrown: it becomes `RequestError` / `ListError` and goes to `crash`.
- Localize error text with the constructor's `failureMessage: (error) => ...` (default: `defaultFailureMessage`, one English sentence). Pass the same function to every notifier.
- `P` is any type (a record, a class, `Null` for no arguments).
