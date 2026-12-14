/// The store's review sheet. Providers live in `kit_review_<provider>`.
abstract interface class StoreReview {
  /// Whether the review sheet can be shown on this device.
  Future<bool> isAvailable();

  /// Asks the OS to show the review sheet; it may decide not to.
  Future<void> requestReview();

  /// Opens the app's store page; iOS and macOS need [appStoreId].
  Future<void> openStoreListing({String? appStoreId});
}
