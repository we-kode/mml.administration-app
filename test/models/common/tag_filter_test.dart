import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';

void main() {
  test('clears lists, flags and the date and notifies once', () {
    final day = DateTime(2026, 12, 24);
    final filter = ID3TagFilter(isFolderView: false)
      ..[ID3TagFilters.artists] = ['a']
      ..[ID3TagFilters.syncStates] = [1]
      ..[ID3TagFilters.unassigned] = true
      ..[ID3TagFilters.date] = DateTimeRange(start: day, end: day)
      ..setInverted(ID3TagFilters.artists, true);
    var notified = 0;
    filter.addListener(() => notified++);
    expect(filter.hasFilters, isTrue);

    filter.clearFilters();

    expect(notified, 1);
    expect(filter.hasFilters, isFalse);
    expect(filter.inverted, isEmpty);
    expect([filter.startDate, filter.endDate], [null, null]);
  });

  test('keeps the shown folder and its date', () {
    final day = DateTime(2026, 12, 24);
    final filter = ID3TagFilter(
      startDate: day,
      endDate: day,
      isFolderView: true,
    )..[ID3TagFilters.genres] = ['g'];

    filter.clearFilters();
    expect((filter.startDate, filter.isGrouped), (day, true));
    expect(filter.hasFilters, isFalse);

    filter.clear(ID3TagFilters.folderView);
    expect((filter.startDate, filter.isGrouped), (null, false));
  });

  test('only selected values can be excluded', () {
    final filter = ClientTagFilter()
      ..setInverted(ClientTagFilters.online, true)
      ..setInverted(ClientTagFilters.groups, true);

    expect(filter.inverted, [ClientTagFilters.groups]);

    filter
      ..[ClientTagFilters.online] = true
      ..clear(ClientTagFilters.online);
    expect(filter.isNotEmpty(ClientTagFilters.online), isFalse);
    expect(filter.isInverted(ClientTagFilters.groups), isTrue);
  });
}
