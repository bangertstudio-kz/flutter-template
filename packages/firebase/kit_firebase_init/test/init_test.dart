import 'package:flutter_test/flutter_test.dart';
import 'package:kit_firebase_init/kit_firebase_init.dart';

void main() {
  group('FirebaseEnv', () {
    test('is not complete with one required value empty', () {
      const env = FirebaseEnv(apiKey: 'a', appId: 'b', messagingSenderId: 'c');
      expect(env.isComplete, isFalse);
    });

    test('is complete without iosBundleId', () {
      const env = FirebaseEnv(
        apiKey: 'a',
        appId: 'b',
        messagingSenderId: 'c',
        projectId: 'd',
      );
      expect(env.isComplete, isTrue);
    });
  });

  group('initFirebase', () {
    test(
      'returns false for an incomplete env without calling Firebase',
      () async {
        expect(await initFirebase(const FirebaseEnv()), isFalse);
      },
    );
  });
}
