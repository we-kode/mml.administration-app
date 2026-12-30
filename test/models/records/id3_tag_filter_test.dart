import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/federation/audit_filter.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';

void main() {
  test('excluded tags are sent per category and copied', () {
    final filter = ID3TagFilter(genres: ['genre'], artists: ['artist'])
      ..setInverted(ID3TagFilters.genres, true);

    expect(filter.toJson()['inverted'], [ID3TagFilters.genres]);

    final copy = ID3TagFilter()..replaceWith(filter);
    expect(copy.isInverted(ID3TagFilters.genres), isTrue);
    expect(copy.isInverted(ID3TagFilters.artists), isFalse);
  });

  test('clearing a tag includes it again', () {
    final filter = ID3TagFilter(genres: ['genre'])
      ..setInverted(ID3TagFilters.genres, true);

    filter.clear(ID3TagFilters.genres);

    expect(filter.isInverted(ID3TagFilters.genres), isFalse);
  });

  test('only filters with selected values can be excluded', () {
    final filter = ID3TagFilter()
      ..setInverted(ID3TagFilters.groups, true)
      ..setInverted(ID3TagFilters.unassigned, true);

    expect(filter.inverted, [ID3TagFilters.groups]);
  });

  test('clients in none of the groups can be loaded', () {
    final filter = ClientTagFilter(groups: ['g'])
      ..setInverted(ClientTagFilters.groups, true)
      ..setInverted(ClientTagFilters.online, true);

    expect(filter.toJson()['inverted'], [ClientTagFilters.groups]);
    filter.clear(ClientTagFilters.groups);
    expect(filter.inverted, isEmpty);
  });

  test('audit filters send only inverted filters with values', () {
    final filter = AuditFilter()
      ..setInverted(AuditFilter.status, true)
      ..setInverted(AuditFilter.instance, true)
      ..statuses = [1];

    expect(filter.toQuery()['inverted'], [AuditFilter.status]);
    filter.reset();
    expect(filter.isInverted(AuditFilter.status), isFalse);
  });

  test('clearing all filters keeps the folder view and notifies once', () {
    final filter = ID3TagFilter(
      genres: ['genre'],
      artists: ['artist'],
      unassigned: true,
      startDate: DateTime(2024),
      endDate: DateTime(2024, 12),
      isFolderView: true,
    );
    filter.setInverted(ID3TagFilters.genres, true);
    var notified = 0;
    filter.addListener(() => notified++);

    expect(filter.hasFilters, isTrue);
    filter.clearFilters();

    expect(notified, 1);
    expect(filter.hasFilters, isFalse);
    expect(filter.isInverted(ID3TagFilters.genres), isFalse);
    expect(filter.isGrouped, isTrue);
    expect(filter.startDate, DateTime(2024));
  });

  test('without the folder view the date is a filter', () {
    final filter = ID3TagFilter(
      startDate: DateTime(2024),
      endDate: DateTime(2024, 12),
    );

    expect(filter.hasFilters, isTrue);
    filter.clearFilters();
    expect(filter.startDate, isNull);
    expect(filter.hasFilters, isFalse);
  });
}
