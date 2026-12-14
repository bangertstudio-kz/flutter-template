import 'package:in_app_review/in_app_review.dart';
import 'package:kit_review/kit_review.dart';

/// [StoreReview] over in_app_review.
final class InAppReviewStoreReview implements StoreReview {
  /// Creates the provider.
  const InAppReviewStoreReview();

  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();

  @override
  Future<void> openStoreListing({String? appStoreId}) =>
      InAppReview.instance.openStoreListing(appStoreId: appStoreId);
}
