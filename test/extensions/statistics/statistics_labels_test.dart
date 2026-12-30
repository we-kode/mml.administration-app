import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations_en.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/models/statistics/statistics_summary.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/services/statistics/statistics_export.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));
  final l = AppLocalizationsEn();

  test('long times are shown as days, short times stay exact', () {
    expect(l.shortDuration(90 * 60), l.duration(90 * 60));
    expect(l.shortDuration(99 * 3600), l.duration(99 * 3600));
    expect(l.shortDuration(100000 * 60), '69 days');
    expect(l.shortDuration(5 * 86400), '5.0 days');
  });

  test('small shares keep one decimal', () {
    expect(l.shareOf(1, 4), '25%');
    expect(l.shareOf(1, 300), '0.3%');
    expect(l.shareOf(0, 0), '0%');
  });

  test('trends name the change or a new entry', () {
    expect(l.trend(StatisticsTopItem(plays: 1, previousPlays: 2)), '-50%');
    expect(l.trend(StatisticsTopItem(plays: 1)), 'new');
  });

  test('large numbers are shown compact', () {
    expect(l.shortNumber(99999), '99,999');
    expect(l.shortNumber(123456), '123K');
  });

  test('the export contains the usage of the livestreams', () {
    final rows = StatisticsExport(l).rows(
      StatisticsReport(
        period: StatisticsPeriod(DateTime(2026, 11, 1), DateTime(2026, 11, 2)),
        summary: StatisticsSummary(
          current: StatisticsKpis(),
          previous: StatisticsKpis(),
        ),
        timeline: const [],
        tops: {for (final d in StatisticsDimension.values) d: const []},
        layout: HeatmapLayout.weekdayHour,
        heatmap: const [],
        livestreams: const [
          StatisticsLivestreamUsage(
            id: 'a',
            name: 'Radio',
            peakListeners: 3,
            averageMinutesPerClient: 90,
            fallbackShare: 0.25,
            availability: 1,
          ),
        ],
      ),
    );

    expect(rows.firstWhere((row) => row.firstOrNull == 'Radio'), [
      'Radio',
      '3',
      '0.0',
      '0.0',
      l.duration(5400),
      '25%',
      '100%',
    ]);
  });
}
