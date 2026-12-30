import 'dart:async';

import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/models/federation/peer.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/services/common/authenticated_hub.dart';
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
  /// Instance of the federation event service.
  static final FederationEventService _instance = FederationEventService._();

  late final AuthenticatedHub _hub = AuthenticatedHub(
    'hub/federation',
    listen: _listen,
  );

  /// Controller of the [events] stream.
  final StreamController<FederationEvent> _events =
      StreamController<FederationEvent>.broadcast();

  /// Private constructor of the service.
  FederationEventService._();

  /// Returns the singleton instance of the [FederationEventService].
  static FederationEventService getInstance() {
    return _instance;
  }

  /// Stream of the received federation events.
  Stream<FederationEvent> get events => _events.stream;

  /// Connects to the server socket. Lost connections are established again
  /// until [close] is called.
  Future<void> connect() => _hub.connect();

  /// Stops the socket connection.
  Future<void> close() => _hub.close();

  void _listen(HubConnection connection) {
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
  }

  Peer? _peer(List<dynamic> args) {
    return args.isNotEmpty ? Peer.fromJson(args.first) : null;
  }
}
