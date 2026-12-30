import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';

void main() {
  test('parses the online status and never sends it', () {
    var client = Client.fromJson({
      'clientId': 'a',
      'isOnline': true,
      'isListening': false,
      'isDeletable': true,
      'groups': [],
    });

    expect(client.isOnline, isTrue);
    expect(client.isListening, isFalse);
    expect(client.toJson().containsKey('isOnline'), isFalse);
  });

  test('the online filter is sent, toggled and cleared', () {
    var filter = ClientTagFilter();
    filter[ClientTagFilters.online] =
        !(filter[ClientTagFilters.online] as bool);

    expect(filter.toJson()['online'], isTrue);
    expect(filter.isNotEmpty(ClientTagFilters.online), isTrue);

    filter.clear(ClientTagFilters.online);
    expect(filter.online, isFalse);
  });

  test('clearing all client filters notifies once', () {
    var filter = ClientTagFilter(groups: ['a'], onlyNew: true);
    filter.setInverted(ClientTagFilters.groups, true);
    var notified = 0;
    filter.addListener(() => notified++);

    expect(filter.hasFilters, isTrue);
    filter.clearFilters();

    expect(notified, 1);
    expect(filter.hasFilters, isFalse);
    expect(filter.isInverted(ClientTagFilters.groups), isFalse);
  });
}
