import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kit_purchases/kit_purchases.dart';
import 'package:kit_purchases_store/kit_purchases_store.dart';

void main() {
  group('StorePurchasesService', () {
    late _FakeIap iap;
    late StorePurchasesService service;

    setUp(() async {
      iap = _FakeIap();
      service = StorePurchasesService(consumableIds: {'coins'}, iap: iap);
      await service.initialize();
    });

    tearDown(() => iap.updates.close());

    test('maps purchased to success and owns the product', () async {
      final answer = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.purchased);

      expect(await answer, isA<PurchaseSuccess>());
      expect(await service.hasPremium(), isTrue);
    });

    test('maps canceled to cancelled', () async {
      final answer = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.canceled);

      expect(await answer, isA<PurchaseCancelled>());
      expect(await service.hasPremium(), isFalse);
    });

    test('maps error to failed with the store message', () async {
      final answer = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.error, error: 'declined');

      expect(
        await answer,
        isA<PurchaseFailed>().having((f) => f.message, 'message', 'declined'),
      );
    });

    test('a restored product counts as premium', () async {
      iap.emit('pro', PurchaseStatus.restored);
      await pumpEventQueue();

      expect(await service.hasPremium(), isTrue);
    });

    test('a bought consumable is not premium', () async {
      final answer = service.buy('coins');
      await pumpEventQueue();
      iap.emit('coins', PurchaseStatus.purchased);

      expect(await answer, isA<PurchaseSuccess>());
      expect(await service.hasPremium(), isFalse);
      expect(iap.consumableBuys, 1);
    });

    test('a second buy of a pending product shares the first answer', () async {
      final first = service.buy('pro');
      final second = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.purchased);

      expect(await first, isA<PurchaseSuccess>());
      expect(await second, isA<PurchaseSuccess>());
      expect(iap.nonConsumableBuys, 1);
    });

    test('a buy that throws fails and does not block the next buy', () async {
      iap.buyError = PlatformException(code: 'duplicate', message: 'busy');
      expect(
        await service.buy('pro'),
        isA<PurchaseFailed>().having((f) => f.message, 'message', 'busy'),
      );

      iap.buyError = null;
      final answer = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.purchased);
      expect(await answer, isA<PurchaseSuccess>());
    });

    test('an unknown product fails without starting a purchase', () async {
      expect(
        await service.buy('missing'),
        isA<PurchaseFailed>().having(
          (f) => f.message,
          'message',
          'unknown product',
        ),
      );
      expect(iap.nonConsumableBuys, 0);
    });

    test('completes the answer even when completePurchase throws', () async {
      iap.completeError = PlatformException(code: 'complete');
      final answer = service.buy('pro');
      await pumpEventQueue();
      iap.emit('pro', PurchaseStatus.purchased, pendingComplete: true);

      expect(await answer, isA<PurchaseSuccess>());
      expect(iap.completed, 1);
    });

    test(
      'a store channel error fails the buy and does not block the next',
      () async {
        iap.availableError = PlatformException(code: 'channel-error');
        expect(await service.products({'pro'}), isEmpty);
        expect(await service.buy('pro'), isA<PurchaseFailed>());

        iap.availableError = null;
        final answer = service.buy('pro');
        await pumpEventQueue();
        iap.emit('pro', PurchaseStatus.purchased);
        expect(await answer, isA<PurchaseSuccess>());
      },
    );

    test('products is empty when the query fails', () async {
      iap.queryError = 'offline';
      expect(await service.products({'pro'}), isEmpty);
    });
  });
}

/// Store with the products 'pro' and 'coins'.
class _FakeIap implements InAppPurchase {
  final updates = StreamController<List<PurchaseDetails>>.broadcast();
  int nonConsumableBuys = 0;
  int consumableBuys = 0;
  int completed = 0;
  PlatformException? buyError;
  PlatformException? completeError;
  String? queryError;
  PlatformException? availableError;

  void emit(
    String id,
    PurchaseStatus status, {
    String? error,
    bool pendingComplete = false,
  }) {
    final details =
        PurchaseDetails(
            productID: id,
            verificationData: PurchaseVerificationData(
              localVerificationData: '',
              serverVerificationData: '',
              source: 'fake',
            ),
            transactionDate: null,
            status: status,
          )
          ..pendingCompletePurchase = pendingComplete
          ..error = error == null
              ? null
              : IAPError(source: 'fake', code: 'error', message: error);
    updates.add([details]);
  }

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => updates.stream;

  @override
  Future<bool> isAvailable() async {
    if (availableError case final e?) throw e;
    return true;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: queryError != null
            ? const []
            : [
                for (final id in ids.intersection({'pro', 'coins'}))
                  ProductDetails(
                    id: id,
                    title: id,
                    description: '',
                    price: r'$1',
                    rawPrice: 1,
                    currencyCode: 'USD',
                  ),
              ],
        notFoundIDs: const [],
        error: queryError == null
            ? null
            : IAPError(source: 'fake', code: 'query', message: queryError!),
      );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    nonConsumableBuys++;
    if (buyError case final e?) throw e;
    return true;
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    consumableBuys++;
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed++;
    if (completeError case final e?) throw e;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
