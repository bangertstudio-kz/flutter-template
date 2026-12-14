/// One page of a paginated query: the query [params] and the page window.
class ListParams<P> {
  /// Creates the window of [limit] items from [offset] for [params].
  const ListParams({
    required this.offset,
    required this.limit,
    required this.params,
  });

  /// The index of the first item of the page.
  final int offset;

  /// The page size.
  final int limit;

  /// The query-specific arguments (filters, search text...).
  final P params;
}

/// One page of a paginated list, or the pages loaded so far.
class ListData<T> {
  /// Creates a page of [items].
  const ListData({
    required this.items,
    required this.hasNextPage,
    this.maxCount,
  });

  /// The items, in order.
  final List<T> items;

  /// Whether another page can be loaded.
  final bool hasNextPage;

  /// The total item count, when the backend reports it.
  final int? maxCount;
}
