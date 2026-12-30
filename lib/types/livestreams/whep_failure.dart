/// Error with the reason, why a livestream can not be played.
enum WhepFailure implements Exception {
  /// The server or the livestream can not be reached.
  network,

  /// The livestream does not send at the moment.
  offline,

  /// The admin may not listen.
  unauthorized,
}
