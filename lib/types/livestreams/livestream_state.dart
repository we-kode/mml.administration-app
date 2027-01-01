/// State of a livestream on the server.
enum LivestreamState {
  /// Stopped by an admin, nobody can listen.
  stopped(0),

  /// The source does not send.
  offline(1),

  /// The source sends.
  online(2),

  /// The source is connected as soon as somebody listens.
  standby(3),

  /// The source can not be used, e.g. because of wrong credentials.
  error(4),

  /// The source is being connected.
  connecting(5),

  /// The source stopped sending and is connected again.
  sourceLost(6);

  /// Value of the state in the api.
  final int value;

  const LivestreamState(this.value);

  /// Returns the state of the api [value], offline for unknown values.
  static LivestreamState fromValue(int? value) => LivestreamState.values
      .firstWhere((s) => s.value == value, orElse: () => offline);

  /// Whether listeners can listen in this state.
  bool get isLive => this == online || this == standby;
}
