import 'package:google_sign_in/google_sign_in.dart';
import 'package:kit_auth/kit_auth.dart';

/// Google Sign-In (iOS, Android, macOS, web).
class GoogleSignInProvider implements SignInProvider {
  GoogleSignInProvider({this.clientId, this.serverClientId});

  /// iOS/macOS OAuth client id; Android takes it from the console + SHA-1.
  final String? clientId;

  /// Web client id of your backend: without it Android returns no idToken.
  final String? serverClientId;

  Future<void>? _init;

  Future<void> _ready() => _init ??= GoogleSignIn.instance.initialize(
    clientId: clientId,
    serverClientId: serverClientId,
  );

  @override
  String get id => 'google';

  @override
  Future<SignInResult> signIn() async {
    try {
      await _ready();
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final token = account.authentication.idToken;
      if (token == null) return const SignInFailed('no id token');
      return SignInSuccess(
        token,
        email: account.email,
        name: account.displayName,
      );
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled
          ? const SignInCancelled()
          : SignInFailed(e.description ?? e.code.name);
    }
  }

  @override
  Future<void> signOut() async {
    await _ready();
    await GoogleSignIn.instance.signOut();
  }
}
