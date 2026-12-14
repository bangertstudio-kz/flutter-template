/// How a purchase ended.
sealed class PurchaseResult {
  /// Creates a result.
  const PurchaseResult();
}

/// The user now owns the product.
class PurchaseSuccess extends PurchaseResult {
  /// Creates a success.
  const PurchaseSuccess();
}

/// The user closed the store sheet.
class PurchaseCancelled extends PurchaseResult {
  /// Creates a cancellation.
  const PurchaseCancelled();
}

/// The purchase did not go through.
class PurchaseFailed extends PurchaseResult {
  /// Creates a failure with the store's [message].
  const PurchaseFailed(this.message);

  /// What went wrong, as the store reports it.
  final String message;
}
