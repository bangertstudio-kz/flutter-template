/// Biometrics: Face ID, Touch ID and fingerprint behind [Biometrics].
/// Providers live in `kit_biometrics_<provider>`.
library;

/// Face ID / Touch ID / fingerprint.
abstract interface class Biometrics {
  /// Whether this device can check a face or a finger at all. Never throws.
  Future<bool> isAvailable();

  /// Runs the system check with [reason] on its prompt and returns whether
  /// it passed. With [allowDevicePasscode] the device passcode is accepted
  /// as a fallback. Never throws: every failure reads as "not passed".
  Future<bool> authenticate(String reason, {bool allowDevicePasscode = false});
}
