import 'package:kit_storage/kit_storage.dart';

/// Asks for a store review, at most once per [cooldown].
///
/// Call [maybeAsk] at a happy moment (a finished task, a streak). The OS may
/// still decide not to show the sheet; the attempt counts either way.
class ReviewService {
  ReviewService(
    this._storage, {
    required StoreReview store,
    DateTime Function()? now,
    this.cooldown = const Duration(days: 7),
  }) : _review = store,
       _now = now ?? DateTime.now;

  final KeyValueStorage _storage;
  final StoreReview _review;
  final DateTime Function() _now;
  final Duration cooldown;

  static const _lastAskKey = 'kit_review.last_ask_ms';

  /// Whether a review may be asked for now.
  Future<bool> canAsk() async {
    final last = int.tryParse(await _storage.getString(_lastAskKey) ?? '');
    final cooledDown =
        last == null ||
        _now().difference(DateTime.fromMillisecondsSinceEpoch(last)) >=
            cooldown;
    return cooledDown && await _review.isAvailable();
  }

  /// Shows the review sheet if [canAsk], and starts the cooldown.
  Future<void> maybeAsk() async {
    if (!await canAsk()) return;
    await _storage.setString(_lastAskKey, '${_now().millisecondsSinceEpoch}');
    await _review.requestReview();
  }

  /// Opens the store page directly, e.g. from a "Rate us" settings row.
  Future<void> openStore({String? appStoreId}) =>
      _review.openStoreListing(appStoreId: appStoreId);
}

/// The store's review sheet. Providers live in `kit_review_<provider>`.
abstract interface class StoreReview {
  Future<bool> isAvailable();
  Future<void> requestReview();
  Future<void> openStoreListing({String? appStoreId});
}
