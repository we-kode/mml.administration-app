import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/services/common/authenticated_hub.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Service, which keeps the online status of the clients up to date with the
/// changes sent by the server over a socket connection while an admin is
/// logged in.
class ClientStatusService {
  /// Instance of the client status service.
  static final ClientStatusService _instance = ClientStatusService._();

  late final AuthenticatedHub _hub = AuthenticatedHub(
    'hub/client/status',
    listen: _listen,
  );
  final Map<String, ValueNotifier<ClientStatus?>> _statuses = {};
  final StreamController<(String, ClientStatus)> _changes =
      StreamController.broadcast();

  ClientStatusService._();

  /// Creates a service, which is not connected to a server.
  @visibleForTesting
  ClientStatusService.test();

  /// Returns the singleton instance of the [ClientStatusService].
  static ClientStatusService getInstance() {
    return _instance;
  }

  /// Stream of the client ids and their new status.
  Stream<(String, ClientStatus)> get changes => _changes.stream;

  /// Returns the status of the client with [clientId], which is null as long
  /// as it is not known.
  ValueListenable<ClientStatus?> of(String clientId) =>
      _statuses.putIfAbsent(clientId, () => ValueNotifier(null));

  /// Sets the [status] of the client with [clientId], e.g. after it was loaded
  /// or changed on the server.
  void update(String clientId, ClientStatus status) {
    var notifier = _statuses.putIfAbsent(clientId, () => ValueNotifier(null));
    if (notifier.value == status) {
      return;
    }

    notifier.value = status;
    _changes.add((clientId, status));
  }

  /// Connects to the server socket. Lost connections are established again
  /// until [close] is called.
  Future<void> connect() => _hub.connect();

  /// Stops the socket connection.
  Future<void> close() => _hub.close();

  void _listen(HubConnection connection) {
    connection.on('CLIENT_STATUS_CHANGED', (args) {
      if (args.isEmpty || args.first is! Map) {
        return;
      }

      var data = args.first as Map;
      update(
        data['clientId'] as String,
        ClientStatus(
          isOnline: data['isOnline'] == true,
          isListening: data['isListening'] == true,
        ),
      );
    });
  }
}
