import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/models/federation/audit_status.dart';
import 'package:mml_admin/models/federation/record_sync_info.dart';
import 'package:mml_admin/models/federation/record_sync_state.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/federation/federation_events.dart';
import 'package:mml_admin/view_models/federation/transfer.dart';

FederationEvent _progress(
  String instance,
  int transferred, {
  String id = 'r',
}) => FederationEvent(
  FederationEventType.progress,
  progress: TransferProgress(
    instance: instance,
    direction: SyncDirection.outgoing,
    transferred: transferred,
    size: 100,
    recordId: id,
  ),
);

FederationEvent _finished(String id) => FederationEvent(
  FederationEventType.auditAdded,
  entry: AuditEntry.fromJson({
    'entryId': '1',
    'timestamp': '2026-12-29T12:00:00Z',
    'action': 0,
    'status': AuditStatus.success,
    'source': 'a',
    'target': 'b',
    'recordIds': [id],
  }),
);

void main() {
  test('follows the transfers of its record', () async {
    var events = StreamController<FederationEvent>.broadcast(sync: true);
    addTearDown(events.close);
    var loaded = <String>[];
    var record = Record(recordId: 'r')..syncState = RecordSyncState.pending;
    var vm = TransferViewModel(
      record,
      events: events.stream,
      loadSync: (id) async {
        loaded.add(id);
        return RecordSyncInfo();
      },
    );
    var changes = 0;
    vm.addListener(() => changes++);
    expect((vm.isPending, vm.progress), (true, null));

    events
      ..add(_progress('a', 50))
      ..add(_progress('b', 100))
      ..add(_progress('a', 0, id: 'other'))
      ..add(_finished('other'));
    expect((vm.progress, changes), (0.75, 2));
    expect(loaded, isEmpty);

    events.add(_finished('r'));
    await pumpEventQueue();
    expect((vm.isPending, changes), (false, 3));
    expect(loaded, ['r']);

    vm.dispose();
    expect(events.hasListener, isFalse);
  });
}
