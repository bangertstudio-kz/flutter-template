import 'dart:async';

import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kit_purchases/kit_purchases.dart';

/// [PurchasesService] straight on App Store / Google Play (in_app_purchase).
///
/// Limitation: no server, so [hasPremium] knows only what this session bought
/// or restored, and receipts are not validated. Use kit_purchases_apphud (or
/// your own backend) when that matters.
final class StorePurchasesService implements PurchasesService {
  /// Creates the service; [iap] replaces `InAppPurchase.instance` in tests.
  /// Nothing talks to the store until the first call.
  StorePurchasesService({this.consumableIds = const {}, InAppPurchase? iap})
    : _injected = iap;

  /// Products bought with buyConsumable (coins, credits); the rest are
  /// non-consumables or subscriptions.
  final Set<String> consumableIds;

  final InAppPurchase? _injected;

  // Lazy: `InAppPurchase.instance` connects to the store when first read.
  InAppPurchase get _iap => _injected ?? InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _updates;
  final _details = <String, ProductDetails>{};
  final _pending = <String, Completer<PurchaseResult>>{};
  final _owned = <String>{};

  /// Starts listening to the store's purchase stream; safe to call twice.
  @override
  Future<void> initialize() async {
    _updates ??= _iap.purchaseStream.listen(
      _onUpdates,
      onError: _failAllPending,
    );
  }

  @override
  Future<List<Product>> products(Set<String> ids) async {
    final ProductDetailsResponse response;
    try {
      if (!await _iap.isAvailable()) return const [];
      response = await _iap.queryProductDetails(ids);
    } on PlatformException {
      return const [];
    }
    if (response.error != null) return const [];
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

  /// Starts the store sheet; the answer arrives on the purchase stream.
  @override
  Future<PurchaseResult> buy(String productId) async {
    if (_pending[productId] case final inFlight?) return inFlight.future;
    final answer = Completer<PurchaseResult>();
    _pending[productId] = answer;
    if (await _start(productId) case final failure?) {
      _finish(productId, failure);
    }
    return answer.future;
  }

  @override
  Future<bool> restore() async {
    try {
      await _iap.restorePurchases();
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasPremium() async => _owned.isNotEmpty;

  /// Opens the store sheet; returns the failure when it could not.
  Future<PurchaseFailed?> _start(String productId) async {
    if (!_details.containsKey(productId)) await products({productId});
    final details = _details[productId];
    if (details == null) return const PurchaseFailed('unknown product');
    final param = PurchaseParam(productDetails: details);
    try {
      final started = consumableIds.contains(productId)
          ? await _iap.buyConsumable(purchaseParam: param)
          : await _iap.buyNonConsumable(purchaseParam: param);
      return started ? null : const PurchaseFailed('not started');
    } on PlatformException catch (e) {
      return PurchaseFailed(e.message ?? e.code);
    }
  }

  void _onUpdates(List<PurchaseDetails> purchases) {
    for (final p in purchases) {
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
      _finish(p.productID, result);
      if (p.pendingCompletePurchase) unawaited(_complete(p));
    }
  }

  /// Finishes the transaction; unfinished ones come back on every launch.
  Future<void> _complete(PurchaseDetails purchase) async {
    try {
      await _iap.completePurchase(purchase);
    } on PlatformException {
      // The store re-delivers it on the next launch; nothing to do now.
    }
  }

  void _finish(String productId, PurchaseResult result) =>
      _pending.remove(productId)?.complete(result);

  void _failAllPending(Object error) {
    for (final id in _pending.keys.toList()) {
      _finish(id, PurchaseFailed('$error'));
    }
  }
}
