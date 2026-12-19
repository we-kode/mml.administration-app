import 'dart:async';

import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/models/federation/peer.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Types of federation events sent by the server.
enum FederationEventType {
  /// A partner requested a registration.
  requestReceived,

  /// A partner was changed or removed.
  stateChanged,

  /// A new audit log entry was written.
  auditAdded,

  /// A part of a record was transferred.
  progress,
}

/// A federation event sent by the server.
class FederationEvent {
  /// The type of the event.
  final FederationEventType type;

  /// The changed partner for [FederationEventType.requestReceived] and
  /// [FederationEventType.stateChanged] events.
  final Peer? peer;

  /// The new entry for [FederationEventType.auditAdded] events.
  final AuditEntry? entry;

  /// The progress for [FederationEventType.progress] events.
  final TransferProgress? progress;

  /// Initializes the event.
  const FederationEvent(this.type, {this.peer, this.entry, this.progress});
}

/// Service receiving the federation events of the server over a socket
/// connection while an admin is logged in.
class FederationEventService {
  final UserService _userService = UserService.getInstance();

  /// Instance of the federation event service.
  static final FederationEventService _instance = FederationEventService._();

  /// Delay before the connection is established again after it was lost.
  static const Duration _reconnectDelay = Duration(seconds: 30);

  /// Instance of the [SecureStorageService] to handle data in the secure
  /// storage.
  final SecureStorageService _secureStore = SecureStorageService.getInstance();

  /// Controller of the [events] stream.
  final StreamController<FederationEvent> _events =
      StreamController<FederationEvent>.broadcast();

  HubConnection? _connection;

  Timer? _reconnectTimer;

  bool _isActive = false;

  /// Private constructor of the service.
  FederationEventService._();

  /// Returns the singleton instance of the [FederationEventService].
  static FederationEventService getInstance() {
    return _instance;
  }

  /// Stream of the received federation events.
  Stream<FederationEvent> get events => _events.stream;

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

    final builder = HubConnectionBuilder()
      ..url = 'https://$serverName/hub/federation'
      ..httpConnectionOptions = HttpConnectionOptions(
        headers: {"App-Key": "$appKey", "Authorization": "Bearer $accessToken"},
      )
      ..logLevel = LogLevel.error
      ..reconnect = false;

    final connection = builder.build();
    connection.on('FEDERATION_REQUEST_RECEIVED', (args) {
      _events.add(
        FederationEvent(FederationEventType.requestReceived, peer: _peer(args)),
      );
    });
    connection.on('FEDERATION_STATE_CHANGED', (args) {
      _events.add(
        FederationEvent(FederationEventType.stateChanged, peer: _peer(args)),
      );
    });
    connection.on('FEDERATION_AUDIT_ADDED', (args) {
      _events.add(
        FederationEvent(
          FederationEventType.auditAdded,
          entry: args.isNotEmpty ? AuditEntry.fromJson(args.first) : null,
        ),
      );
    });
    connection.on('FEDERATION_PROGRESS', (args) {
      if (args.isNotEmpty) {
        _events.add(
          FederationEvent(
            FederationEventType.progress,
            progress: TransferProgress.fromJson(args.first),
          ),
        );
      }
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

      // Servers without synchronization do not provide the socket.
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

  Peer? _peer(List<dynamic> args) {
    return args.isNotEmpty ? Peer.fromJson(args.first) : null;
  }
}
