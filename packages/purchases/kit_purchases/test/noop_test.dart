import 'package:kit_purchases/kit_purchases.dart';
import 'package:test/test.dart';

void main() {
  test(
    'NoopPurchasesService.buy fails with "unavailable" and owns nothing',
    () async {
      const p = NoopPurchasesService();
      expect(
        await p.buy('pro'),
        isA<PurchaseFailed>().having(
          (f) => f.message,
          'message',
          'unavailable',
        ),
      );
      expect(await p.products({'pro'}), isEmpty);
      expect(await p.hasPremium(), isFalse);
    },
  );
}
