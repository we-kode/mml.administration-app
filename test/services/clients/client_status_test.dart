import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/services/clients/client_status.dart';

void main() {
  test('updates the status of a client once per change', () async {
    var service = ClientStatusService.test();
    var changes = <(String, ClientStatus)>[];
    var subscription = service.changes.listen(changes.add);
    const listening = ClientStatus(isOnline: true, isListening: true);

    expect(service.of('a').value, isNull);
    service.update('a', listening);
    service.update('a', listening);
    service.update(
      'a',
      const ClientStatus(isOnline: false, isListening: false),
    );
    await Future<void>.delayed(Duration.zero);

    expect(service.of('a').value!.isOnline, isFalse);
    expect(changes, hasLength(2));
    await subscription.cancel();
  });
}
