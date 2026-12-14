/// Firebase startup from dart-define values, for the Firebase adapter
/// packages: [FirebaseEnv] and [initFirebase].
library;

import 'package:firebase_core/firebase_core.dart';

/// Firebase project values for the current platform (Android and iOS each
/// have their own apiKey and appId in the Firebase console).
final class FirebaseEnv {
  /// Creates the values; an empty one means "not configured".
  const FirebaseEnv({
    this.apiKey = '',
    this.appId = '',
    this.messagingSenderId = '',
    this.projectId = '',
    this.iosBundleId = '',
  });

  /// The app's Web API key.
  final String apiKey;

  /// The app's Firebase app id.
  final String appId;

  /// The Cloud Messaging sender id.
  final String messagingSenderId;

  /// The Firebase project id.
  final String projectId;

  /// The iOS bundle id; optional, empty on Android.
  final String iosBundleId;

  /// Whether every required value is set: all but [iosBundleId].
  bool get isComplete =>
      [apiKey, appId, messagingSenderId, projectId].every((v) => v.isNotEmpty);
}

/// Initializes Firebase from [env] and returns true.
///
/// Returns false, without calling Firebase, when [env] is not
/// [FirebaseEnv.isComplete]: the Firebase adapters are then left out. Throws
/// the `FirebaseException` of `Firebase.initializeApp` when it fails.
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
