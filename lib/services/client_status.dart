import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/client_status.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Service, which keeps the online status of the clients up to date with the
/// changes sent by the server over a socket connection while an admin is
/// logged in.
class ClientStatusService {
  final UserService _userService = UserService.getInstance();

  /// Instance of the client status service.
  static final ClientStatusService _instance = ClientStatusService._();

  /// Delay before the connection is established again after it was lost.
  static const Duration _reconnectDelay = Duration(seconds: 30);

  final SecureStorageService _secureStore = SecureStorageService.getInstance();
  final Map<String, ValueNotifier<ClientStatus?>> _statuses = {};
  final StreamController<(String, ClientStatus)> _changes =
      StreamController.broadcast();

  HubConnection? _connection;
  Timer? _reconnectTimer;
  bool _isActive = false;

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
  /// until [close] is called. A rejected access token is renewed once, unless
  /// [refreshed] tells that it was renewed already.
  Future<void> connect({bool refreshed = false}) async {
    _isActive = true;
    _reconnectTimer?.cancel();
    final serverName = await _secureStore.get(
      SecureStorageService.serverNameStorageKey,
    );
    final appKey = await _secureStore.get(
      SecureStorageService.appKeyStorageKey,
    );
    final accessToken = await _userService.validAccessToken();

    final connection =
        (HubConnectionBuilder()
              ..url = 'https://$serverName/hub/client/status'
              ..httpConnectionOptions = HttpConnectionOptions(
                headers: {
                  "App-Key": "$appKey",
                  "Authorization": "Bearer $accessToken",
                },
              )
              ..logLevel = LogLevel.error
              ..reconnect = false)
            .build();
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
    connection.onclose((_) => _reconnectWithNewToken(connection));
    _connection = connection;

    try {
      await connection.startAsync();
    } on HttpException catch (e) {
      if (e.statusCode == 401 && !refreshed) {
        _connection = null;
        try {
          await _userService.refreshToken();
        } catch (_) {
          _scheduleReconnect();
          return;
        }

        if (_isActive) {
          await connect(refreshed: true);
        }
        return;
      }

      // Servers without online status do not provide the socket.
      if (e.statusCode != 404) {
        _scheduleReconnect();
      }
    } catch (_) {
      _scheduleReconnect();
    }
  }

  /// Stops the socket connection.
  Future<void> close() async {
    _isActive = false;
    _reconnectTimer?.cancel();
    final connection = _connection;
    _connection = null;
    try {
      await connection?.stopAsync();
    } catch (_) {
      // The connection is closed already.
    }
  }

  // The server closes the connection, when the access token expires, so it is
  // renewed before connecting again.
  Future<void> _reconnectWithNewToken(HubConnection connection) async {
    if (!_isActive || _connection != connection) {
      return;
    }

    _connection = null;
    try {
      await _userService.refreshToken();
    } catch (_) {
      _scheduleReconnect();
      return;
    }

    if (_isActive) {
      await connect(refreshed: true);
    }
  }

  void _scheduleReconnect() {
    if (!_isActive) {
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, () {
      if (_isActive) {
        connect();
      }
    });
  }
}
