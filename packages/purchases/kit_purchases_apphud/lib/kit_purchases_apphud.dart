import 'package:apphud/apphud.dart';
import 'package:apphud/models/apphud_models/composite/apphud_product_composite.dart';
import 'package:kit_purchases/kit_purchases.dart';

/// [PurchasesService] over Apphud: receipts validated server-side, premium
/// status from Apphud. iOS and Android only.
class ApphudPurchasesService implements PurchasesService {
  ApphudPurchasesService({required this.apiKey, this.userId});

  final String apiKey;

  /// Your own user id, so purchases follow the account across devices.
  final String? userId;

  @override
  Future<void> initialize() async {
    await Apphud.start(apiKey: apiKey, userID: userId);
  }

  @override
  Future<List<Product>> products(Set<String> ids) async => [
    for (final p in await Apphud.products())
      if (_product(p) case final product? when ids.contains(product.id))
        product,
  ];

  @override
  Future<PurchaseResult> buy(String productId) async {
    final r = await Apphud.purchase(productId: productId);
    final error = r.error;
    if (error == null) return const PurchaseSuccess();
    // StoreKit SKErrorPaymentCancelled = 2; Play BillingResponseCode.USER_CANCELED = 1.
    if (error.errorCode == 2 || error.billingResponseCode == 1) {
      return const PurchaseCancelled();
    }
    return PurchaseFailed(error.message ?? 'unknown');
  }

  @override
  Future<void> restore() async {
    await Apphud.restorePurchases();
  }

  @override
  Future<bool> hasPremium() => Apphud.hasPremiumAccess();

  Product? _product(ApphudProductComposite p) {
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
