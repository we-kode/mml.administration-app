import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/statistics/client_statistics.dart';
import 'package:mml_admin/models/statistics/client_statistics_day.dart';

void main() {
  test('the share of the reporting devices is unknown for older servers', () {
    expect(ClientStatistics.fromJson({'total': 4}).sharingShare, isNull);
    expect(
      ClientStatistics.fromJson({
        'total': 4,
        'sharingStatistics': 3,
      }).sharingShare,
      0.75,
    );
  });

  final statistics = ClientStatistics(
    days: [
      ClientStatisticsDay(
        date: DateTime(2025, 12, 31),
        total: 3,
        registered: 1,
        active: 2,
      ),
      ClientStatisticsDay(
        date: DateTime(2026, 1, 1),
        total: 4,
        registered: 2,
        deletedByClient: 1,
        active: 1,
      ),
      ClientStatisticsDay(
        date: DateTime(2026, 1, 2),
        total: 2,
        deletedByAdmin: 2,
        active: 4,
      ),
    ],
  );

  test('sums the changes of the period', () {
    expect(statistics.registered, 3);
    expect(statistics.deletedByAdmin, 2);
    expect(statistics.deletedByClient, 1);
  });

  test('keeps the days in daily periods', () {
    expect(statistics.points(), same(statistics.days));
  });

  test('sums up the years with the total of their last day', () {
    final years = statistics.points(yearly: true);

    expect(years.map((y) => y.date), [DateTime(2025), DateTime(2026)]);
    expect(years.last.total, 2);
    expect(years.last.registered, 2);
    expect(years.last.deleted, 3);
    expect(years.last.active, 3);
  });
}
