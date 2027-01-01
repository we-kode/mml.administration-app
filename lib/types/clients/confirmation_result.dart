/// Result of confirming the code of a device.
enum ConfirmationResult {
  /// The device can be approved.
  confirmed,

  /// The entered code is not the one of the device.
  wrongCode,

  /// The device does not exist anymore, e.g. after too many wrong codes.
  rejected,
}
