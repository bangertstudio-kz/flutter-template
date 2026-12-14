import 'package:apphud/apphud.dart';
// Not exported by package:apphud, but it is the type Apphud.products() returns.
import 'package:apphud/models/apphud_models/composite/apphud_product_composite.dart';
import 'package:flutter/services.dart';
import 'package:kit_purchases/kit_purchases.dart';

/// [PurchasesService] over Apphud: receipts validated server-side, premium
/// status from Apphud. iOS and Android only.
final class ApphudPurchasesService implements PurchasesService {
  /// Creates the service for the Apphud [apiKey].
  const ApphudPurchasesService({required this.apiKey, this.userId});

  /// StoreKit `SKErrorPaymentCancelled`.
  static const _storeKitCancelled = 2;

  /// Play Billing `BillingResponseCode.USER_CANCELED`.
  static const _playCancelled = 1;

  /// The Apphud SDK key.
  final String apiKey;

  /// Your own user id, so purchases follow the account across devices.
  final String? userId;

  /// Starts the Apphud SDK.
  @override
  Future<void> initialize() => Apphud.start(apiKey: apiKey, userID: userId);

  @override
  Future<List<Product>> products(Set<String> ids) async {
    try {
      return [
        for (final p in await Apphud.products())
          if (_toProduct(p) case final product? when ids.contains(product.id))
            product,
      ];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<PurchaseResult> buy(String productId) async {
    try {
      final error = (await Apphud.purchase(productId: productId)).error;
      if (error == null) return const PurchaseSuccess();
      if (error.errorCode == _storeKitCancelled ||
          error.billingResponseCode == _playCancelled) {
        return const PurchaseCancelled();
      }
      return PurchaseFailed(error.message ?? 'unknown');
    } on PlatformException catch (e) {
      return PurchaseFailed(e.message ?? e.code);
    }
  }

  @override
  Future<bool> restore() async {
    try {
      final result = await Apphud.restorePurchases();
      return result.error == null;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasPremium() => Apphud.hasPremiumAccess();

  static Product? _toProduct(ApphudProductComposite p) {
    if (p.skProductWrapper case final sk?) {
      return Product(
        id: sk.productIdentifier,
        title: sk.localizedTitle,
        description: sk.localizedDescription,
        price: '${sk.price} ${sk.priceLocale.currencyCode ?? ''}'.trim(),
      );
    }
    if (p.productDetailsWrapper case final pd?) {
      return Product(
        id: pd.productId,
        title: pd.title,
        description: pd.description,
        price:
            pd.oneTimePurchaseOfferDetails?.formattedPrice ??
            pd
                .subscriptionOfferDetails
                ?.firstOrNull
                ?.pricingPhases
                .firstOrNull
                ?.formattedPrice ??
            '',
      );
    }
    return null;
  }
}
