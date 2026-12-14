/// Sign-in: [SignInProvider] interface and [SignInResult].
///
/// A provider only proves who the user is: it returns the provider's id
/// token. Exchanging it for your own session (and storing tokens) is the
/// app's job.
library;

sealed class SignInResult {
  const SignInResult();
}

class SignInSuccess extends SignInResult {
  const SignInSuccess(
    this.idToken, {
    this.authorizationCode,
    this.email,
    this.name,
  });

  /// The JWT your backend verifies with the provider's public keys.
  final String idToken;

  /// Apple only: the one-time code your backend can trade for refresh tokens.
  final String? authorizationCode;
  final String? email;

  /// Apple sends the name on the first sign-in only.
  final String? name;
}

class SignInCancelled extends SignInResult {
  const SignInCancelled();
}

class SignInFailed extends SignInResult {
  const SignInFailed(this.message);

  final String message;
}

/// One way to sign in. Each kit_auth_* package implements this.
abstract interface class SignInProvider {
  /// Stable id for analytics and the backend route: `apple`, `google`.
  String get id;

  Future<SignInResult> signIn();
  Future<void> signOut();
}
