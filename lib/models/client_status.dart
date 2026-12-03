/// Online status of a client.
class ClientStatus {
  /// Whether the client is online.
  final bool isOnline;

  /// Whether the online client is listening to something.
  final bool isListening;

  /// Initializes the status.
  const ClientStatus({required this.isOnline, required this.isListening});

  @override
  bool operator ==(Object other) =>
      other is ClientStatus &&
      other.isOnline == isOnline &&
      other.isListening == isListening;

  @override
  int get hashCode => Object.hash(isOnline, isListening);
}
