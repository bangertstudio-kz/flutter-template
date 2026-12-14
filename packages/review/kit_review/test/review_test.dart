import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:kit_review/kit_review.dart';
import 'package:kit_storage/kit_storage.dart';

class _FakeReview implements InAppReview {
  int requests = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> requestReview() async => requests++;
  @override
  Future<void> openStoreListing({
    String? appStoreId,
    String? microsoftStoreId,
  }) async {}
}

void main() {
  test(
    'maybeAsk asks once, then not again until the cooldown has passed',
    () async {
      var now = DateTime(2026, 1, 1);
      final fake = _FakeReview();
      final review = ReviewService(
        MockKeyValueStorage(),
        review: fake,
        now: () => now,
        cooldown: const Duration(days: 7),
      );

      await review.maybeAsk();
      await review.maybeAsk();
      expect(fake.requests, 1);

      now = now.add(const Duration(days: 6));
      await review.maybeAsk();
      expect(fake.requests, 1);

      now = now.add(const Duration(days: 2));
      await review.maybeAsk();
      expect(fake.requests, 2);
    },
  );
}
