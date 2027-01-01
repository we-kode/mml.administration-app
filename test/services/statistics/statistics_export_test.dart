import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mml_admin/l10n/admin_app_localizations_en.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/models/statistics/statistics_summary.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/services/statistics/statistics_export.dart';
import 'package:mml_admin/services/statistics/statistics_pdf.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));
  final export = StatisticsExport(AppLocalizationsEn());
  final report = StatisticsReport(
    period: StatisticsPeriod(DateTime(2026, 11, 1), DateTime(2026, 11, 2)),
    summary: StatisticsSummary(
      current: StatisticsKpis(
        plays: 4,
        listenedSeconds: 3725,
        topTenPlays: 4,
        discoveredRecords: 1,
        distinctRecords: 2,
        livestreamSeconds: 120,
      ),
      previous: StatisticsKpis(plays: 2, listenedSeconds: 100),
    ),
    timeline: [
      StatisticsTimelinePoint(date: DateTime(2026, 11, 1), plays: 1),
      StatisticsTimelinePoint(
        date: DateTime(2026, 11, 2),
        plays: 3,
        livestreamListeners: 5,
      ),
    ],
    tops: {
      for (var dimension in StatisticsDimension.values)
        dimension: dimension == StatisticsDimension.record
            ? [
                StatisticsTopItem(name: 'Say "hi"', detail: 'Band', plays: 4),
                StatisticsTopItem(plays: 1),
              ]
            : <StatisticsTopItem>[],
    },
    layout: HeatmapLayout.weekdayHour,
    heatmap: [
      StatisticsHeatmapCell(
        row: 1,
        column: 20,
        plays: 4,
        averageLivestreamListeners: 2,
      ),
    ],
    sharingShare: 0.6,
    trends: StatisticsTrends(
      rising: [StatisticsTopItem(name: 'Up', plays: 3, previousPlays: 1)],
    ),
    discovered: [StatisticsTopItem(name: 'Fresh', plays: 2)],
    genres: StatisticsGenreTrend(
      buckets: [DateTime(2026, 10, 26), DateTime(2026, 11, 2)],
      totals: [1, 3],
      genres: [
        StatisticsGenreSeries(id: 'g', name: 'Rock', plays: [1, 0]),
      ],
    ),
  );

  test('the rows contain key figures, top lists, heatmap and timeline', () {
    var rows = export.rows(report);

    expect(rows[1].single, contains('(currently 60%)'));

    expect(rows, contains(equals(['Plays', '–', '+100%'])));
    expect(rows, contains(equals(['Listening time', '–', '+3,625%'])));
    expect(rows, contains(equals(['Say "hi" · Band', '100%', '0%'])));
    expect(rows, contains(equals(['Unknown', '25%', '0%'])));
    expect(
      rows,
      contains(equals(['Monday, 20:00 – 21:00', '100%', '0%', '0', '2'])),
    );
    expect(rows, contains(equals(['2026-11-02', '100%', '0%', '0', '5'])));
    expect(rows, contains(equals(['Share of the top 10', '100%', '–'])));
    expect(rows, contains(equals(['Newly discovered', '50%', '–'])));
    expect(
      rows,
      contains(equals(['Livestream listening time', '2:00 min', '–'])),
    );
    expect(rows, contains(equals(['Up', '+200%'])));
    expect(rows, contains(equals(['Fresh', '50%', '0%'])));
    expect(rows, contains(equals(['Rock', '100%', '0%'])));
  });

  test('the csv starts with a byte order mark and quotes all values', () {
    var bytes = export.csv(report);

    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    var text = utf8.decode(bytes.skip(3).toList());
    expect(text, contains('"Say ""hi"" · Band";"100%";"0%"'));
    expect(text.split('\r\n').first, '"Statistics";"11/1/2026 – 11/2/2026"');
  });

  test('the pdf is created', () async {
    var bytes = await StatisticsPdf(
      AppLocalizationsEn(),
    ).create(report, lightColorScheme);

    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });

  test('the pdf is created in a background isolate', () async {
    var bytes = await StatisticsExport.pdfInBackground(
      AppLocalizationsEn(),
      report,
      lightColorScheme,
    );

    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });
}
