import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kit_biometrics/kit_biometrics.dart';
import 'package:local_auth/local_auth.dart';

/// [Biometrics] over local_auth. Every failure reads as "not passed".
class LocalAuthBiometrics implements Biometrics {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _auth.canCheckBiometrics && await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(
    String reason, {
    bool devicePasscode = false,
  }) async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: !devicePasscode,
      );
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
