/// Sign-in: the [SignInProvider] interface and its [SignInResult].
///
/// A provider only proves who the user is: it returns the provider's id
/// token. Exchanging it for your own session (and storing tokens) is the
/// app's job.
library;

/// How a sign-in ended.
sealed class SignInResult {
  /// Creates a result.
  const SignInResult();
}

/// The provider confirmed the user.
class SignInSuccess extends SignInResult {
  /// Creates a success carrying the provider's [idToken].
  const SignInSuccess({
    required this.idToken,
    this.authorizationCode,
    this.email,
    this.name,
  });

  /// The JWT your backend verifies with the provider's public keys.
  final String idToken;

  /// Apple only: the one-time code your backend can trade for refresh tokens.
  final String? authorizationCode;

  /// The user's email; null when the provider withholds it (Apple sends it
  /// on the first sign-in only, possibly as a private relay address).
  final String? email;

  /// The user's display name; Apple sends it on the first sign-in only.
  final String? name;
}

/// The user closed the sign-in sheet.
class SignInCancelled extends SignInResult {
  /// Creates a cancellation.
  const SignInCancelled();
}

/// The sign-in did not go through.
class SignInFailed extends SignInResult {
  /// Creates a failure with the provider's [message].
  const SignInFailed(this.message);

  /// What went wrong, as the provider reports it.
  final String message;
}

/// One way to sign in. Each kit_auth_* package implements this.
abstract interface class SignInProvider {
  /// Stable id for analytics and the backend route: `apple`, `google`.
  String get id;

  /// Shows the provider's sign-in UI. Never throws: every failure, including
  /// an unsupported platform, comes back as [SignInFailed].
  Future<SignInResult> signIn();

  /// Forgets the provider's session. Never throws.
  Future<void> signOut();
}
