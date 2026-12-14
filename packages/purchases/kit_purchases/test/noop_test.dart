import 'package:kit_purchases/kit_purchases.dart';
import 'package:test/test.dart';

void main() {
  group('NoopPurchasesService', () {
    const service = NoopPurchasesService();

    test('buy fails with "unavailable"', () async {
      expect(
        await service.buy('pro'),
        isA<PurchaseFailed>().having(
          (f) => f.message,
          'message',
          'unavailable',
        ),
      );
    });

    test('has no products, no premium and nothing to restore', () async {
      expect(await service.products({'pro'}), isEmpty);
      expect(await service.hasPremium(), isFalse);
      expect(await service.restore(), isFalse);
    });
  });
}
