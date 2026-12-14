import 'package:kit_auth/kit_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Sign in with Apple (iOS and macOS natively).
class AppleSignInProvider implements SignInProvider {
  const AppleSignInProvider();

  @override
  String get id => 'apple';

  @override
  Future<SignInResult> signIn() async {
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final token = c.identityToken;
      if (token == null) return const SignInFailed('no identity token');
      final name = '${c.givenName ?? ''} ${c.familyName ?? ''}'.trim();
      return SignInSuccess(
        token,
        authorizationCode: c.authorizationCode,
        email: c.email,
        name: name.isEmpty ? null : name,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      return e.code == AuthorizationErrorCode.canceled
          ? const SignInCancelled()
          : SignInFailed(e.message);
    }
  }

  /// Apple has no client-side sign-out; forget the session in your app.
  @override
  Future<void> signOut() async {}
}
