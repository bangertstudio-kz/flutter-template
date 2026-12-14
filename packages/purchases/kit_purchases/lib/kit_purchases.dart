/// In-app purchases: [PurchasesService] interface plus [NoopPurchasesService].
library;

/// A product as the store shows it.
class Product {
  const Product({
    required this.id,
    required this.title,
    this.description = '',
    this.price = '',
  });

  final String id;
  final String title;
  final String description;

  /// Localized, with currency, e.g. "4,99 €". Empty when the store gives none.
  final String price;
}

/// How a purchase ended.
sealed class PurchaseResult {
  const PurchaseResult();
}

class PurchaseSuccess extends PurchaseResult {
  const PurchaseSuccess();
}

class PurchaseCancelled extends PurchaseResult {
  const PurchaseCancelled();
}

class PurchaseFailed extends PurchaseResult {
  const PurchaseFailed(this.message);

  final String message;
}

/// One purchases provider. Each kit_purchases_* package implements this.
abstract interface class PurchasesService {
  Future<void> initialize();

  /// The products with [ids] the store knows; unknown ids are left out.
  Future<List<Product>> products(Set<String> ids);
  Future<PurchaseResult> buy(String productId);

  /// Restores earlier purchases (required by App Review for a "Restore" button).
  Future<void> restore();

  /// Whether the user owns an active subscription or non-consumable.
  Future<bool> hasPremium();
}

/// Purchases that are never available: the fallback off-store.
class NoopPurchasesService implements PurchasesService {
  const NoopPurchasesService();

  @override
  Future<void> initialize() async {}
  @override
  Future<List<Product>> products(Set<String> ids) async => const [];
  @override
  Future<PurchaseResult> buy(String productId) async =>
      const PurchaseFailed('unavailable');
  @override
  Future<void> restore() async {}
  @override
  Future<bool> hasPremium() async => false;
}
