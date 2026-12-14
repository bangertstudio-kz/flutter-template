import 'package:flutter/services.dart';
import 'package:kit_auth/kit_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// [SignInProvider] over Sign in with Apple (iOS and macOS natively).
final class AppleSignInProvider implements SignInProvider {
  /// Creates the provider.
  const AppleSignInProvider();

  @override
  String get id => 'apple';

  @override
  Future<SignInResult> signIn() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final token = credential.identityToken;
      if (token == null) return const SignInFailed('no id token');
      final name =
          '${credential.givenName ?? ''} ${credential.familyName ?? ''}'.trim();
      return SignInSuccess(
        idToken: token,
        authorizationCode: credential.authorizationCode,
        email: credential.email,
        name: name.isEmpty ? null : name,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      return e.code == AuthorizationErrorCode.canceled
          ? const SignInCancelled()
          : SignInFailed(e.message);
    } on SignInWithAppleNotSupportedException catch (e) {
      return SignInFailed(e.message);
    } on SignInWithAppleCredentialsException catch (e) {
      return SignInFailed(e.message);
    } on PlatformException catch (e) {
      return SignInFailed(e.message ?? e.code);
    }
  }

  /// Does nothing: Apple has no client-side sign-out, so forget the session
  /// in your app.
  @override
  Future<void> signOut() async {}
}
