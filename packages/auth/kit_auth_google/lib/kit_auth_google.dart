import 'dart:async';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kit_auth/kit_auth.dart';

/// [SignInProvider] over Google Sign-In (iOS, Android, macOS). Web needs
/// Google's own rendered button, so [signIn] fails there.
final class GoogleSignInProvider implements SignInProvider {
  /// Creates the provider with the OAuth client ids.
  GoogleSignInProvider({this.clientId, this.serverClientId});

  /// iOS/macOS OAuth client id; Android takes it from the console + SHA-1.
  final String? clientId;

  /// Web client id of your backend: without it Android returns no idToken.
  final String? serverClientId;

  Future<void>? _init;

  @override
  String get id => 'google';

  @override
  Future<SignInResult> signIn() async {
    try {
      await _initialize();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return const SignInFailed('not supported on this platform');
      }
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final token = account.authentication.idToken;
      if (token == null) return const SignInFailed('no id token');
      return SignInSuccess(
        idToken: token,
        email: account.email,
        name: account.displayName,
      );
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled
          ? const SignInCancelled()
          : SignInFailed(e.description ?? e.code.name);
    } on PlatformException catch (e) {
      return SignInFailed(e.message ?? e.code);
    } on UnimplementedError {
      return const SignInFailed('not supported on this platform');
    }
  }

  /// Signs out of Google. A failure is ignored: the app forgets its own
  /// session either way, and the next [signIn] shows the account picker.
  @override
  Future<void> signOut() async {
    try {
      await _initialize();
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      return;
    } on PlatformException {
      return;
    } on UnimplementedError {
      return;
    }
  }

  /// Initializes the SDK once; a failed attempt is retried on the next call.
  Future<void> _initialize() {
    final run = _init ??= GoogleSignIn.instance.initialize(
      clientId: clientId,
      serverClientId: serverClientId,
    );
    // Forget a failed run, whatever it threw, so the next call retries.
    unawaited(
      run.then(
        (_) {},
        onError: (Object _) {
          if (_init == run) _init = null;
        },
      ),
    );
    return run;
  }
}
