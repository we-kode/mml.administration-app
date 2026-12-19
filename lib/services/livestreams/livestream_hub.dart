import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/livestreams/livestream_level.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/types/livestream_state.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Keeps the state, listeners, diagnostics and loudness of livestreams up to
/// date with the changes sent by the server, while a view retains it.
class LivestreamHubService {
  final UserService _userService = UserService.getInstance();

  static final LivestreamHubService _instance = LivestreamHubService._();

  /// Delay before a lost connection is established again.
  static const Duration reconnectDelay = Duration(seconds: 2);

  /// Delay before the next try, after the server rejected even a renewed
  /// access token.
  static const Duration rejectedDelay = Duration(minutes: 1);

  final SecureStorageService _secureStore = SecureStorageService.getInstance();
  final StreamController<(String, LivestreamState)> _statuses =
      StreamController.broadcast();
  final StreamController<(String, int, int)> _listeners =
      StreamController.broadcast();
  final StreamController<(String, int, String?)> _diagnostics =
      StreamController.broadcast();
  final Map<String, ValueNotifier<LivestreamLevel?>> _levels = {};
  final Map<String, int> _levelUsers = {};

  HubConnection? _connection;
  Timer? _reconnectTimer;
  int _users = 0;
  int _session = 0;

  LivestreamHubService._();

  /// Returns the singleton instance of the [LivestreamHubService].
  static LivestreamHubService getInstance() => _instance;

  /// Livestream ids and their new state.
  Stream<(String, LivestreamState)> get statusChanges => _statuses.stream;

  /// Livestream ids with their listeners and listeners over HLS.
  Stream<(String, int, int)> get listenerChanges => _listeners.stream;

  /// Livestream ids with the restarts of today and the last error.
  Stream<(String, int, String?)> get diagnosticChanges => _diagnostics.stream;

  /// Connects to the server, if no other view keeps the connection.
  void retain() {
    if (_users++ == 0) {
      unawaited(_connect(++_session, refreshed: false));
    }
  }

  /// Closes the connection, when no view keeps it any longer.
  void release() {
    if (--_users > 0) {
      return;
    }

    _users = 0;
    _session++;
    _reconnectTimer?.cancel();
    final connection = _connection;
    _connection = null;
    unawaited(connection?.stopAsync().catchError((_) {}));
  }

  /// Returns the loudness of the livestream [id], which is received while
  /// [subscribeLevels] was called more often than [unsubscribeLevels].
  ValueListenable<LivestreamLevel?> levels(String id) =>
      _levels.putIfAbsent(id, () => ValueNotifier(null));

  /// Starts receiving the loudness of the livestream [id].
  void subscribeLevels(String id) {
    _levelUsers[id] = (_levelUsers[id] ?? 0) + 1;
    if (_levelUsers[id] == 1) {
      _invoke('SubscribeLevels', id);
    }
  }

  /// Stops receiving the loudness of the livestream [id].
  void unsubscribeLevels(String id) {
    final users = (_levelUsers[id] ?? 1) - 1;
    if (users > 0) {
      _levelUsers[id] = users;
      return;
    }

    _levelUsers.remove(id);
    _levels[id]?.value = null;
    _invoke('UnsubscribeLevels', id);
  }

  Future<void> _connect(int session, {required bool refreshed}) async {
    _reconnectTimer?.cancel();
    final server = await _secureStore.get(
      SecureStorageService.serverNameStorageKey,
    );
    final appKey = await _secureStore.get(
      SecureStorageService.appKeyStorageKey,
    );
    final token = await _userService.validAccessToken();
    if (session != _session) {
      return;
    }

    final connection =
        (HubConnectionBuilder()
              ..url = 'https://$server/hub/livestream'
              ..httpConnectionOptions = HttpConnectionOptions(
                headers: {
                  "App-Key": "$appKey",
                  "Authorization": "Bearer $token",
                },
              )
              ..logLevel = LogLevel.error
              ..reconnect = false)
            .build();
    connection.on('LIVESTREAM_STATUS', (args) {
      if (_data(args) case final data?) {
        final state = LivestreamState.fromValue(
          (data['state'] as num?)?.toInt(),
        );
        if (state != LivestreamState.online) {
          _levels[data['id']]?.value = null;
        }
        _statuses.add((data['id'] as String, state));
      }
    });
    connection.on('LIVESTREAM_LISTENERS', (args) {
      if (_data(args) case final data?) {
        _listeners.add((
          data['id'] as String,
          (data['listeners'] as num?)?.toInt() ?? 0,
          (data['fallbackListeners'] as num?)?.toInt() ?? 0,
        ));
      }
    });
    connection.on('LIVESTREAM_DIAGNOSTICS', (args) {
      if (_data(args) case final data?) {
        _diagnostics.add((
          data['id'] as String,
          (data['restarts'] as num?)?.toInt() ?? 0,
          data['lastError'] as String?,
        ));
      }
    });
    connection.on('LIVESTREAM_LEVELS', (args) {
      if (_data(args) case final data?) {
        _levels[data['id']]?.value = LivestreamLevel.fromJson(data);
      }
    });
    connection.onclose((_) => _reconnectWithNewToken(session, connection));
    _connection = connection;

    try {
      await connection.startAsync();
      if (session != _session) {
        await connection.stopAsync();
        return;
      }

      for (final id in _levelUsers.keys) {
        _invoke('SubscribeLevels', id);
      }
    } on HttpException catch (e) {
      if (_connection == connection) {
        _connection = null;
      }

      if (e.statusCode == 401 && !refreshed) {
        try {
          await _userService.refreshToken();
        } catch (_) {
          _scheduleReconnect(rejectedDelay);
          return;
        }

        if (session == _session) {
          await _connect(session, refreshed: true);
        }
      } else if (e.statusCode == 401) {
        _scheduleReconnect(rejectedDelay);
      } else if (e.statusCode != 404) {
        _scheduleReconnect();
      }
    } catch (_) {
      if (_connection == connection) {
        _connection = null;
      }
      _scheduleReconnect();
    }
  }

  // The server closes the connection, when the access token expires, so it is
  // renewed before connecting again.
  Future<void> _reconnectWithNewToken(
    int session,
    HubConnection connection,
  ) async {
    if (session != _session || _connection != connection) {
      return;
    }

    _connection = null;
    try {
      await _userService.refreshToken();
    } catch (_) {
      _scheduleReconnect();
      return;
    }

    if (session == _session) {
      await _connect(session, refreshed: true);
    }
  }

  void _scheduleReconnect([Duration delay = reconnectDelay]) {
    final session = _session;
    if (_users == 0) {
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (session == _session) {
        _connect(session, refreshed: false);
      }
    });
  }

  void _invoke(String method, String id) {
    final connection = _connection;
    if (connection?.state == HubConnectionState.connected) {
      unawaited(
        connection!.invokeAsync(method, [id]).then((_) {}, onError: (_) {}),
      );
    }
  }

  static Map<String, dynamic>? _data(List<Object?> args) =>
      args.isNotEmpty && args.first is Map
      ? Map<String, dynamic>.from(args.first as Map)
      : null;
}
