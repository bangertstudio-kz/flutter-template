/// Face ID / Touch ID / fingerprint.
abstract interface class Biometrics {
  /// Whether this device can check a face or a finger at all.
  Future<bool> isAvailable();

  /// The system check with [reason] on its prompt; whether it passed. With
  /// [devicePasscode] the device passcode is accepted as a fallback.
  Future<bool> authenticate(String reason, {bool devicePasscode = false});
}
