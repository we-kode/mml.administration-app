import 'dart:async';

import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/services/settings/server_connection.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Socket connection to the hub at the [path] of the server, which stays
/// connected from [connect] until [close]: a lost connection is established
/// again, and an access token, which the server rejects or which expired, is
/// renewed first. Servers without the hub (404) are left alone.
class AuthenticatedHub {
  /// Path of the hub on the server, e.g. `hub/client/status`.
  final String path;

  /// Registers the handlers of the messages on a new connection.
  final void Function(HubConnection connection) listen;

  /// Delay before the connection is established again after it was lost.
  final Duration reconnectDelay;

  /// Initializes the hub, which is not connected yet.
  AuthenticatedHub(
    this.path, {
    required this.listen,
    this.reconnectDelay = const Duration(seconds: 30),
  });

  final AuthService _authService = AuthService.getInstance();
  HubConnection? _connection;
  Timer? _reconnectTimer;
  bool _isActive = false;

  /// Connects to the hub. A rejected access token is renewed once, unless
  /// [refreshed] tells that it was renewed already.
  Future<void> connect({bool refreshed = false}) async {
    _isActive = true;
    _reconnectTimer?.cancel();
    final connection = await ServerConnection.hub(path);
    listen(connection);
    connection.onclose((_) => _reconnectWithNewToken(connection));
    _connection = connection;

    try {
      await connection.startAsync();
    } on HttpException catch (e) {
      if (e.statusCode == 401 && !refreshed) {
        _connection = null;
        await _renewAndConnect();
        return;
      }

      if (e.statusCode != 404) {
        _scheduleReconnect();
      }
    } catch (_) {
      _scheduleReconnect();
    }
  }

  /// Stops the connection and the attempts to establish it again.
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
    await _renewAndConnect();
  }

  Future<void> _renewAndConnect() async {
    try {
      await _authService.refreshToken();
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
    _reconnectTimer = Timer(reconnectDelay, () {
      if (_isActive) {
        connect();
      }
    });
  }
}
