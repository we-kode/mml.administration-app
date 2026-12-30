/// How admins confirm, that a device to be approved is the expected one.
enum ClientConfirmation {
  /// No code is used or the code is confirmed already.
  off,

  /// The admin compares the code of the device with the shown one.
  compare,

  /// The admin enters the code of the device.
  enter;

  /// Returns the level named [value]. Unknown levels and servers without
  /// levels use no code.
  static ClientConfirmation fromValue(String? value) =>
      values.asNameMap()[value] ?? off;
}
