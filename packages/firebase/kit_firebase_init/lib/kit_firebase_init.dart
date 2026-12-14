import 'package:firebase_core/firebase_core.dart';

/// Firebase project values for the current platform (Android and iOS each
/// have their own apiKey and appId in the Firebase console).
class FirebaseEnv {
  const FirebaseEnv({
    this.apiKey = '',
    this.appId = '',
    this.messagingSenderId = '',
    this.projectId = '',
    this.iosBundleId = '',
  });

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String iosBundleId;

  bool get isComplete =>
      [apiKey, appId, messagingSenderId, projectId].every((v) => v.isNotEmpty);
}

/// Initializes Firebase from [env]. Returns false, without calling Firebase,
/// when [env] is incomplete: the Firebase adapters are then left out.
Future<bool> initFirebase(FirebaseEnv env) async {
  if (!env.isComplete) return false;
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: env.apiKey,
      appId: env.appId,
      messagingSenderId: env.messagingSenderId,
      projectId: env.projectId,
      iosBundleId: env.iosBundleId.isEmpty ? null : env.iosBundleId,
    ),
  );
  return true;
}
