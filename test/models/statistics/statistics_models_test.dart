import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/components/statistics/heatmap_grid.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';

void main() {
  test('key figures derive their rates', () {
    var kpis = StatisticsKpis.fromJson({
      'plays': 10,
      'completedPlays': 4,
      'skips': 2,
      'listenedSeconds': 600,
      'distinctRecords': 5,
      'catalogueRecords': 20,
      'averageActiveListeners': 1.5,
    });

    expect(kpis.averageSeconds, 60);
    expect(kpis.completionRate, 0.4);
    expect(kpis.skipRate, 0.2);
    expect(kpis.coverage, 0.25);
    expect(StatisticsKpis().completionRate, 0);
    expect(kpis.abortedPlays, 4);
    expect(
      StatisticsKpis(plays: 1, completedPlays: 1, skips: 1).abortedPlays,
      0,
    );
  });

  test('status parses optional ranges', () {
    var status = StatisticsStatus.fromJson({
      'enabled': false,
      'retentionDays': 400,
      'years': 5,
      'firstDay': '2026-01-02',
      'firstYear': null,
    });

    expect(status.enabled, isFalse);
    expect(status.firstDay, DateTime(2026, 1, 2));
    expect(status.firstYear, isNull);
  });

  test('periods are sent as days or whole years', () {
    var today = DateTime(2026, 12, 3, 15, 30);

    expect(StatisticsPeriod.lastDays(7, today).toQuery(), {
      'from': '2026-11-27',
      'to': '2026-12-03',
      'yearly': 'false',
    });
    var years = StatisticsPeriod.lastYears(5, today);
    expect(years.toQuery(), {
      'from': '2022-01-01',
      'to': '2026-12-31',
      'yearly': 'true',
    });
    expect(years.label('de'), '2022 – 2026');
  });

  test('the heatmap colors values in its steps', () {
    var grid = HeatmapGrid(
      cells: const [],
      layout: HeatmapLayout.weekdayHour,
      metric: StatisticsMetric.plays,
    );
    expect(grid.level(0, 10), 0);
    expect(grid.level(1, 10), 1);
    expect(grid.level(5, 10), 3);
    expect(grid.level(10, 10), grid.levels);

    var coarse = HeatmapGrid(
      cells: const [],
      layout: HeatmapLayout.weekdayHour,
      metric: StatisticsMetric.plays,
      levels: 2,
    );
    expect(coarse.level(5, 10), 1);
  });

  test('the heatmap has a row per weekday and year', () {
    var weekdays = HeatmapGrid(
      cells: const [],
      layout: HeatmapLayout.weekdayHour,
      metric: StatisticsMetric.plays,
    );
    expect(weekdays.rows(), [1, 2, 3, 4, 5, 6, 0]);
    expect(weekdays.columns(), hasLength(24));

    var years = HeatmapGrid(
      cells: [
        StatisticsHeatmapCell(row: 2026, column: 1),
        StatisticsHeatmapCell(row: 2024, column: 5),
      ],
      layout: HeatmapLayout.yearMonth,
      metric: StatisticsMetric.listeners,
    );
    expect(years.rows(), [2024, 2026]);
  });
}
