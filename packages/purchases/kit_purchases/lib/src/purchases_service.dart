import 'package:kit_purchases/src/product.dart';
import 'package:kit_purchases/src/purchase_result.dart';

/// One purchases provider. Each kit_purchases_* package implements this.
abstract interface class PurchasesService {
  /// Connects to the store; call once at startup, before anything else.
  Future<void> initialize();

  /// Returns the products with [ids] the store knows; unknown ids are left
  /// out. Never throws: empty when the store is unavailable or the query
  /// fails.
  Future<List<Product>> products(Set<String> ids);

  /// Buys [productId] and completes when the store answers. Never throws:
  /// failures come back as [PurchaseFailed]. A second call for a product
  /// that is still being bought returns the same answer.
  Future<PurchaseResult> buy(String productId);

  /// Asks the store to restore earlier purchases (App Review requires a
  /// "Restore" button). Returns false when the store reports a failure;
  /// never throws.
  ///
  /// Restored ownership may arrive after this completes, so read
  /// [hasPremium] afterwards rather than relying on the return value.
  Future<bool> restore();

  /// Whether the user owns an active subscription or non-consumable.
  Future<bool> hasPremium();
}
