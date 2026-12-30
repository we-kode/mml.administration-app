import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/federation/audit_status.dart';
import 'package:mml_admin/models/federation/record_sync_info.dart';
import 'package:mml_admin/models/federation/record_sync_state.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/federation/federation_events.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the transfers of a record to partners, which follows the
/// federation events of the server.
class TransferViewModel extends ChangeNotifier with DisposableNotifier {
  /// The record being sent. Its state is updated.
  Record record;

  final Future<RecordSyncInfo> Function(String recordId) _loadSync;
  final Map<String, double> _fractions = {};
  late final StreamSubscription<FederationEvent> _events;

  /// Initializes the view model and follows the transfers of the [record].
  /// Custom [events] and a function to load the state can be passed for tests.
  TransferViewModel(
    this.record, {
    Stream<FederationEvent>? events,
    Future<RecordSyncInfo> Function(String recordId)? loadSync,
  }) : _loadSync = loadSync ?? FederationService.getInstance().getRecordSync {
    _events = (events ?? FederationEventService.getInstance().events).listen(
      _onEvent,
    );
  }

  /// Whether the record is still being sent.
  bool get isPending => record.syncState == RecordSyncState.pending;

  /// Average share sent to the partners or null, until it is known.
  double? get progress => _fractions.isEmpty
      ? null
      : _fractions.values.reduce((a, b) => a + b) / _fractions.length;

  void _onEvent(FederationEvent event) {
    var progress = event.progress;
    if (progress != null && progress.recordId == record.recordId) {
      _fractions[progress.instance] = progress.fraction;
      notifyListeners();
      return;
    }

    var entry = event.entry;
    if (entry != null &&
        entry.status != AuditStatus.pending &&
        entry.recordIds.contains(record.recordId)) {
      _reloadState();
    }
  }

  // a record can be sent to several partners, so the state is loaded again
  // after each finished operation.
  Future<void> _reloadState() async {
    try {
      var sync = await _loadSync(record.recordId!);
      if (!disposed) {
        record.syncState = sync.ownState;
        notifyListeners();
      }
    } catch (_) {
      // The progress is shown until the list is reloaded.
    }
  }

  @override
  void dispose() {
    _events.cancel();
    super.dispose();
  }
}
