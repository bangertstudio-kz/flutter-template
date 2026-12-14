/// Marker base for the query-specific arguments of a request - the filters,
/// the period, the day. Paging fields live on [ListParams], not here.
abstract class Params {
  const Params();
}

/// One window of a paginated query: [params] plus where the page starts.
class ListParams<P extends Params> {
  const ListParams({
    required this.offset,
    required this.limit,
    required this.params,
  });

  final int offset;
  final int limit;
  final P params;
}

/// One page of a paginated list, or the accumulated pages so far.
class ListData<T> {
  const ListData({
    required this.items,
    required this.hasNextPage,
    this.maxCount,
  });

  final List<T> items;
  final bool hasNextPage;
  final int? maxCount;
}
