import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/masonry.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/components/statistics/donut_chart.dart';
import 'package:mml_admin/components/statistics/genre_trend_chart.dart';
import 'package:mml_admin/components/statistics/heatmap_grid.dart';
import 'package:mml_admin/components/statistics/statistics_section.dart';
import 'package:mml_admin/components/statistics/timeline_chart.dart';
import 'package:mml_admin/components/statistics/top_list.dart';
import 'package:mml_admin/components/statistics/trend_list.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:mml_admin/theme/wkd_chart_colors.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/views/statistics/statistics_hint.dart';

/// Sections of the statistics of the played records: the course, peak times,
/// top lists, outcomes, trends, genres and discoveries.
class ListeningStatistics extends StatelessWidget {
  /// View model of the statistics.
  final StatisticsViewModel vm;

  /// Available width.
  final double width;

  /// Initializes the sections.
  const ListeningStatistics({super.key, required this.vm, required this.width});

  /// Smallest width of a section next to another section (40rem).
  static const double minWidth = WkdSpace.s4 * 40;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: WkdSpace.s6,
      children: [
        _timeline(),
        Masonry(
          width: width,
          minWidth: minWidth,
          gap: WkdSpace.s6,
          sections: [
            (_peakTimes(), 1.0),
            (_topLists(), 1.3),
            (_outcome(context), 0.6),
            (_trends(), 0.9),
            if (vm.genre case var genre?) (_genres(genre), 1.0),
            (_discovered(), vm.discovered.isEmpty ? 0.3 : 1.0),
          ],
        ),
      ],
    );
  }

  /// Section with the course of a metric.
  Widget _timeline() {
    var locales = vm.locales;
    return StatisticsSection(
      title: locales.timeline,
      actions: [
        _metricSelector(
          StatisticsViewModel.courseMetrics,
          vm.timelineMetric,
          vm.selectTimelineMetric,
        ),
      ],
      child: TimelineChart(
        period: vm.period,
        points: vm.timelinePoints,
        metric: vm.timelineMetric,
      ),
    );
  }

  /// Section with the plays by weekday and hour.
  Widget _peakTimes() {
    var locales = vm.locales;
    return StatisticsSection(
      title: locales.peakTimes,
      actions: [
        SectionDropdown<HeatmapLayout>(
          width: _dropdownWidth,
          values: HeatmapLayout.values,
          selected: vm.layout,
          label: locales.layout,
          onSelected: (layout) => vm.selectHeatmap(layout, vm.heatmapMetric),
        ),
        _metricSelector(
          StatisticsViewModel.courseMetrics,
          vm.heatmapMetric,
          (metric) => vm.selectHeatmap(vm.layout, metric),
        ),
      ],
      child: HeatmapGrid(
        cells: vm.heatmap,
        layout: vm.layout,
        metric: vm.heatmapMetric,
      ),
    );
  }

  /// Section with the most played records, artists, albums or genres.
  Widget _topLists() {
    var locales = vm.locales;
    return StatisticsSection(
      title: locales.topLists,
      actions: [
        SectionDropdown<StatisticsDimension>(
          width: _dropdownWidth,
          values: StatisticsDimension.values,
          selected: vm.dimension,
          label: locales.dimension,
          onSelected: (dimension) => vm.selectTop(dimension, vm.topMetric),
        ),
        _metricSelector(
          StatisticsViewModel.topMetrics,
          vm.topMetric,
          (metric) => vm.selectTop(vm.dimension, metric),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (vm.topMetric == StatisticsMetric.skipRate) ...[
            StatisticsHint(
              locales.skipRateHint(StatisticsViewModel.minRatePlays),
            ),
            const SizedBox(height: WkdSpace.s2),
          ],
          vm.top.isEmpty
              ? Text(locales.statisticsEmpty)
              : TopList(
                  items: vm.top,
                  metric: vm.topMetric,
                  total: vm.topMetric == StatisticsMetric.time
                      ? vm.summary?.current.listenedSeconds ?? 0
                      : vm.summary?.current.plays ?? 0,
                ),
        ],
      ),
    );
  }

  /// Section with how the plays ended.
  Widget _outcome(BuildContext context) {
    var locales = vm.locales;
    var chart = WkdChartColors.of(context);
    var kpis = vm.summary?.current;
    return StatisticsSection(
      title: locales.playOutcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatisticsHint(locales.playOutcomeHint),
          const SizedBox(height: WkdSpace.s3),
          DonutChart(
            sharesOnly: true,
            parts: [
              (
                label: locales.playCompleted,
                value: kpis?.completedPlays ?? 0,
                color: chart[0],
              ),
              (
                label: locales.playSkipped,
                value: kpis?.skips ?? 0,
                color: chart[1],
              ),
              (
                label: locales.playAborted,
                value: kpis?.abortedPlays ?? 0,
                color: chart[2],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section with the rising and falling entries.
  Widget _trends() {
    var locales = vm.locales;
    return StatisticsSection(
      title: locales.trendsTitle,
      actions: [
        SectionDropdown<StatisticsDimension>(
          width: _dropdownWidth,
          values: StatisticsDimension.values,
          selected: vm.trendDimension,
          label: locales.dimension,
          onSelected: vm.selectTrends,
        ),
      ],
      child: TrendList(trends: vm.trends),
    );
  }

  /// Section with the records played for the first time.
  Widget _discovered() {
    var locales = vm.locales;
    var discoveredRecords = vm.summary?.current.discoveredRecords;
    return StatisticsSection(
      title: locales.discoveredTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatisticsHint(
            discoveredRecords == null
                ? locales.discoveredUnknown
                : locales.discoveredHint,
          ),
          if (vm.discovered.isNotEmpty) ...[
            const SizedBox(height: WkdSpace.s2),
            TopList(
              items: vm.discovered,
              metric: StatisticsMetric.plays,
              total: vm.summary?.current.plays ?? 0,
            ),
          ],
        ],
      ),
    );
  }

  /// Section with the shares of the genres over time.
  Widget _genres(StatisticsGenreSeries genre) {
    var locales = vm.locales;
    return StatisticsSection(
      title: locales.genreTrendTitle,
      actions: [
        SectionDropdown<StatisticsGenreSeries>(
          width: _dropdownWidth,
          values: vm.genreTrend.genres,
          selected: genre,
          label: (g) =>
              '${g.name} · ${locales.percent(vm.genreTrend.totalShare(g))}',
          onSelected: vm.selectGenre,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatisticsHint(
            locales.genreTrendHint(locales.bucket(vm.genreBucket)),
          ),
          const SizedBox(height: WkdSpace.s3),
          GenreTrendChart(
            trend: vm.genreTrend,
            selected: genre,
            dateFormat: locales.bucketFormat(vm.genreBucket),
          ),
        ],
      ),
    );
  }

  Widget _metricSelector(
    List<StatisticsMetric> metrics,
    StatisticsMetric selected,
    void Function(StatisticsMetric) onSelected,
  ) {
    return SegmentedButton<StatisticsMetric>(
      showSelectedIcon: false,
      segments: [
        for (var metric in metrics)
          ButtonSegment(value: metric, label: Text(vm.locales.metric(metric))),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }
}

/// Width of the dropdown menus of the sections (15rem).
const double _dropdownWidth = WkdSpace.s4 * 15;
