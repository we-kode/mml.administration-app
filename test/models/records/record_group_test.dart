import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/types/records/record_grouping.dart';

class _FakeContext extends Fake implements BuildContext {}

void main() {
  final date = DateTime.utc(2026, 11, 4, 23, 30);

  Record record({String? album, String? albumId, DateTime? recordDate}) {
    return Record.fromJson({
      'recordId': 'r1',
      'title': 'Title',
      'duration': 1000,
      'groups': [],
      'date': ?recordDate?.toIso8601String(),
      'album': ?album,
      'albumId': ?albumId,
    });
  }

  test('group contains no album text without an album', () {
    final group = record(recordDate: date).getGroup(_FakeContext())!;

    expect(group, isNot(contains('null')));
    expect(group, isNot(contains(':')));
  });

  test('header shows the day first or the album first', () {
    final item = record(album: 'Album', recordDate: date);
    final group = item.getGroup(_FakeContext())!;

    final (day, album) = item.getDateAndAlbumLines(group);
    expect(group, '$day: $album');
    expect(album, 'Album');
    expect(item.getDateAndAlbumLines(group, albumFirst: true), ('Album', day));
  });

  test('header has one line without an album', () {
    final item = record(recordDate: date);
    final group = item.getGroup(_FakeContext())!;

    expect(item.getDateAndAlbumLines(group, albumFirst: true), (group, null));
  });

  test('group filter contains the day and the album', () {
    final filter =
        record(album: 'Album', albumId: 'a1', recordDate: date).getGroupFilter()
            as ID3TagFilter;

    expect(filter.albums, ['a1']);
    expect(filter.startDate, DateTime.utc(2026, 11, 4));
    expect(filter.endDate, DateTime.utc(2026, 11, 4));
  });

  test('group filter contains only the day without an album', () {
    final filter = record(recordDate: date).getGroupFilter() as ID3TagFilter;

    expect(filter.albums, isEmpty);
  });

  test('group filter does not exist, if the server sends no album id', () {
    expect(record(album: 'Album', recordDate: date).getGroupFilter(), isNull);
  });

  test('does not send the album id back', () {
    final json = record(album: 'A', albumId: 'a1', recordDate: date).toJson();

    expect(json.containsKey('albumId'), isFalse);
  });

  test('replacing resets all former filter values and notifies once', () {
    final filter = ID3TagFilter(
      artists: ['artist'],
      groups: ['group'],
      instances: ['instance'],
    )..unassigned = true;
    var notified = 0;
    filter.addListener(() => notified++);

    filter.replaceWith(ID3TagFilter(albums: ['a1']));

    expect(notified, 1);
    expect(filter.albums, ['a1']);
    expect(filter.artists, isEmpty);
    expect(filter.groups, isEmpty);
    expect(filter.instances, isEmpty);
    expect(filter.unassigned, isFalse);
  });

  test('filters the group of every grouping by its id', () {
    final item = Record.fromJson({
      'recordId': 'r1',
      'title': 'Title',
      'duration': 1000,
      'groups': [],
      'date': date.toIso8601String(),
      'albumId': 'al',
      'artistId': 'ar',
      'genreId': 'ge',
    });

    ID3TagFilter of(RecordGrouping grouping) =>
        item.getGroupFilterOf(grouping) as ID3TagFilter;

    expect(of(RecordGrouping.album).albums, ['al']);
    expect(of(RecordGrouping.artist).artists, ['ar']);
    expect(of(RecordGrouping.genre).genres, ['ge']);
    expect(of(RecordGrouping.date).startDate, DateTime.utc(2026, 11, 4));
    expect(of(RecordGrouping.date).albums, isEmpty);
    expect(item.getGroupFilterOf(RecordGrouping.none), isNull);
  });

  test('groups without a value cannot be filtered', () {
    expect(
      record(recordDate: date).getGroupFilterOf(RecordGrouping.artist),
      isNull,
    );
  });
}
