import 'package:kit_review/kit_review.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:test/test.dart';

void main() {
  group('ReviewService', () {
    late DateTime now;
    late _FakeStoreReview store;
    late ReviewService review;

    setUp(() {
      now = DateTime(2026, 1, 1);
      store = _FakeStoreReview();
      review = ReviewService(
        storage: MockKeyValueStorage(),
        store: store,
        now: () => now,
        cooldown: const Duration(days: 7),
      );
    });

    test('asks once, then not again until the cooldown has passed', () async {
      await review.maybeAsk();
      await review.maybeAsk();
      expect(store.requests, 1);

      now = now.add(const Duration(days: 6));
      await review.maybeAsk();
      expect(store.requests, 1);

      now = now.add(const Duration(days: 2));
      await review.maybeAsk();
      expect(store.requests, 2);
    });

    test('concurrent calls ask once', () async {
      await Future.wait([review.maybeAsk(), review.maybeAsk()]);
      expect(store.requests, 1);
    });

    test('does not ask when the store sheet is unavailable', () async {
      store.available = false;

      expect(await review.canAsk(), isFalse);
      await review.maybeAsk();
      expect(store.requests, 0);
    });
  });
}

class _FakeStoreReview implements StoreReview {
  bool available = true;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing({String? appStoreId}) async {}
}
