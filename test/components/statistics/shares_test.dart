import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/statistics/donut_chart.dart';
import 'package:mml_admin/components/statistics/heatmap_grid.dart';
import 'package:mml_admin/components/statistics/timeline_chart.dart';
import 'package:mml_admin/components/statistics/top_list.dart';
import 'package:mml_admin/components/statistics/trend_list.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );

  final day = DateTime(2026, 11, 1);
  final points = [
    StatisticsTimelinePoint(date: day, plays: 7, activeListeners: 3),
    StatisticsTimelinePoint(
      date: DateTime(2026, 11, 2),
      plays: 14,
      activeListeners: 12,
    ),
  ];
  final period = StatisticsPeriod(day, DateTime(2026, 11, 2));

  testWidgets('the course shows plays in percent, but listeners as number', (
    tester,
  ) async {
    await pump(
      tester,
      TimelineChart(
        period: period,
        points: points,
        metric: StatisticsMetric.plays,
      ),
    );
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('14'), findsNothing);

    await pump(
      tester,
      TimelineChart(
        period: period,
        points: points,
        metric: StatisticsMetric.listeners,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('the heatmap shows plays relative to the highest cell', (
    tester,
  ) async {
    await pump(
      tester,
      HeatmapGrid(
        cells: [
          StatisticsHeatmapCell(row: 1, column: 8, plays: 5),
          StatisticsHeatmapCell(
            row: 1,
            column: 9,
            plays: 20,
            averageListeners: 6,
          ),
        ],
        layout: HeatmapLayout.weekdayHour,
        metric: StatisticsMetric.listeners,
      ),
    );

    Finder tooltip(String text) => find.byWidgetPredicate(
      (w) => w is Tooltip && (w.message ?? '').contains(text),
    );
    expect(tooltip('Plays 25% '), findsOneWidget);
    expect(tooltip('Plays 100% · listening time 0% · Ø 6'), findsOneWidget);
    expect(find.textContaining('(6)'), findsOneWidget);
  });

  testWidgets('lists and the outcome name shares only', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          TopList(
            items: [StatisticsTopItem(name: 'A', plays: 30, skips: 3)],
            metric: StatisticsMetric.plays,
            total: 120,
          ),
          TrendList(
            trends: StatisticsTrends(
              rising: [StatisticsTopItem(name: 'B', plays: 9)],
              falling: [
                StatisticsTopItem(name: 'C', plays: 8, previousPlays: 16),
              ],
            ),
          ),
          const DonutChart(
            sharesOnly: true,
            parts: [
              (label: 'x', value: 11, color: Colors.blue),
              (label: 'y', value: 33, color: Colors.green),
            ],
          ),
        ],
      ),
    );

    expect(find.text('25%'), findsNWidgets(2));
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('new'), findsOneWidget);
    expect(find.text('-50%'), findsOneWidget);
    for (final number in ['30', '9', '8', '16', '11', '33', '44']) {
      expect(find.text(number), findsNothing);
    }
  });
}
