import 'package:kit_review/src/store_review.dart';
import 'package:kit_storage/kit_storage.dart';

/// Asks for a store review, at most once per [cooldown].
///
/// Call [maybeAsk] at a happy moment (a finished task, a streak). The OS may
/// still decide not to show the sheet; the attempt counts either way.
class ReviewService {
  /// Creates the service; [now] replaces the clock in tests.
  ReviewService({
    required this._storage,
    required this._store,
    DateTime Function()? now,
    this.cooldown = const Duration(days: 7),
  }) : _now = now ?? DateTime.now;

  static const _lastAskKey = 'kit_review.last_ask_ms';

  /// The least time between two asks.
  final Duration cooldown;

  final KeyValueStorage _storage;
  final StoreReview _store;
  final DateTime Function() _now;
  Future<void>? _asking;

  /// Whether a review may be asked for now.
  Future<bool> canAsk() async {
    final last = int.tryParse(await _storage.getString(_lastAskKey) ?? '');
    final cooledDown =
        last == null ||
        _now().difference(DateTime.fromMillisecondsSinceEpoch(last)) >=
            cooldown;
    return cooledDown && await _store.isAvailable();
  }

  /// Shows the review sheet if [canAsk], and starts the cooldown. Calls made
  /// while one is running share it.
  Future<void> maybeAsk() =>
      _asking ??= _ask().whenComplete(() => _asking = null);

  /// Opens the store page directly, e.g. from a "Rate us" settings row.
  Future<void> openStore({String? appStoreId}) =>
      _store.openStoreListing(appStoreId: appStoreId);

  Future<void> _ask() async {
    if (!await canAsk()) return;
    await _storage.setString(_lastAskKey, '${_now().millisecondsSinceEpoch}');
    await _store.requestReview();
  }
}
