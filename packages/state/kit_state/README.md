# kit_state

Small state helpers on `ChangeNotifier`: requests, paginated lists, per-id data, scopes.

---

## Features 🚀

- **`RequestNotifier`:** initial, loading, success, error, with analytics and crash reporting built in.
- **`PaginatedListNotifier`:** pages, refresh, load more; the latest request wins.
- **`KeyedNotifier`:** data by id.
- **`NotifierScope` / `MultiScope`:** provide and read notifiers without boilerplate.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_state:
    path: ../../packages/state/kit_state
```

Install:

```bash
make get
```

---

## Usage

### Example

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

---

## Removing

1. Delete `packages/state/kit_state`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
2. Delete `apps/app/lib/demo/state_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
