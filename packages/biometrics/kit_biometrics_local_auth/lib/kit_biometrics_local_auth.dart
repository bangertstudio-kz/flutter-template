import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kit_biometrics/kit_biometrics.dart';
import 'package:local_auth/local_auth.dart';

/// [Biometrics] over local_auth. Every failure reads as "not passed".
final class LocalAuthBiometrics implements Biometrics {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _check(
    () async =>
        await _auth.canCheckBiometrics && await _auth.isDeviceSupported(),
  );

  @override
  Future<bool> authenticate(
    String reason, {
    bool allowDevicePasscode = false,
  }) => _check(
    () => _auth.authenticate(
      localizedReason: reason,
      biometricOnly: !allowDevicePasscode,
    ),
  );

  /// Runs [check], reading web and every local_auth failure as false.
  Future<bool> _check(Future<bool> Function() check) async {
    if (kIsWeb) return false;
    try {
      return await check();
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
