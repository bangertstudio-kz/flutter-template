import 'package:flutter_test/flutter_test.dart';
import 'package:kit_firebase_init/kit_firebase_init.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('initFirebase with an empty FirebaseEnv returns false without touching Firebase', () async {
    expect(await initFirebase(const FirebaseEnv()), isFalse);
  });

  test('FirebaseEnv with one required field empty is not complete', () {
    const env = FirebaseEnv(apiKey: 'a', appId: 'b', messagingSenderId: 'c');
    expect(env.isComplete, isFalse);
  });
}
