import 'package:kit_purchases/src/product.dart';
import 'package:kit_purchases/src/purchase_result.dart';
import 'package:kit_purchases/src/purchases_service.dart';

/// [PurchasesService] with no store: the fallback off mobile.
final class NoopPurchasesService implements PurchasesService {
  /// Creates the no-op service.
  const NoopPurchasesService();

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Product>> products(Set<String> ids) async => const [];

  @override
  Future<PurchaseResult> buy(String productId) async =>
      const PurchaseFailed('unavailable');

  @override
  Future<bool> restore() async => false;

  @override
  Future<bool> hasPremium() async => false;
}
