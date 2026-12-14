import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kit_purchases/kit_purchases.dart';

/// [PurchasesService] straight on App Store / Google Play (in_app_purchase).
///
/// No server: [hasPremium] knows only what this session bought or restored,
/// and receipts are not validated. Use kit_purchases_apphud (or your own
/// backend) when that matters.
class StorePurchasesService implements PurchasesService {
  StorePurchasesService({this.consumableIds = const {}});

  /// Products bought with buyConsumable (coins, credits); the rest are
  /// non-consumables or subscriptions.
  final Set<String> consumableIds;

  InAppPurchase get _iap => InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _updates;
  final _details = <String, ProductDetails>{};
  final _pending = <String, Completer<PurchaseResult>>{};
  final _owned = <String>{};

  @override
  Future<void> initialize() async {
    _updates ??= _iap.purchaseStream.listen(
      _onUpdates,
      onError: (Object e) => debugPrint('Purchase updates failed: $e'),
    );
  }

  @override
  Future<List<Product>> products(Set<String> ids) async {
    if (!await _iap.isAvailable()) return const [];
    final response = await _iap.queryProductDetails(ids);
    if (response.error case final e?) throw StateError(e.message);
    for (final d in response.productDetails) {
      _details[d.id] = d;
    }
    return [
      for (final d in response.productDetails)
        Product(
          id: d.id,
          title: d.title,
          description: d.description,
          price: d.price,
        ),
    ];
  }

  @override
  Future<PurchaseResult> buy(String productId) async {
    final details = _details[productId] ?? (await _query(productId));
    if (details == null) return const PurchaseFailed('unknown product');
    final answer = _pending[productId] = Completer<PurchaseResult>();
    final param = PurchaseParam(productDetails: details);
    final started = consumableIds.contains(productId)
        ? await _iap.buyConsumable(purchaseParam: param)
        : await _iap.buyNonConsumable(purchaseParam: param);
    if (!started) {
      _pending.remove(productId);
      return const PurchaseFailed('not started');
    }
    return answer.future;
  }

  Future<ProductDetails?> _query(String id) async {
    await products({id});
    return _details[id];
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<bool> hasPremium() async => _owned.isNotEmpty;

  Future<void> _onUpdates(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      // Unfinished transactions come back on every launch otherwise.
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
      final result = switch (p.status) {
        PurchaseStatus.pending => null,
        PurchaseStatus.purchased ||
        PurchaseStatus.restored => const PurchaseSuccess(),
        PurchaseStatus.canceled => const PurchaseCancelled(),
        PurchaseStatus.error => PurchaseFailed(p.error?.message ?? 'unknown'),
      };
      if (result == null) continue;
      if (result is PurchaseSuccess && !consumableIds.contains(p.productID)) {
        _owned.add(p.productID);
      }
      _pending.remove(p.productID)?.complete(result);
    }
  }
}
