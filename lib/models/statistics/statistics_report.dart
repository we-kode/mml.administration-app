import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_summary.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';

/// All statistics of a period, which are exported to a report.
class StatisticsReport {
  /// The evaluated period.
  final StatisticsPeriod period;

  /// Key figures of the period and of the period before.
  final StatisticsSummary summary;

  /// Counters per day or per year.
  final List<StatisticsTimelinePoint> timeline;

  /// Top lists per dimension.
  final Map<StatisticsDimension, List<StatisticsTopItem>> tops;

  /// Layout of the [heatmap].
  final HeatmapLayout layout;

  /// Cells of the heatmap.
  final List<StatisticsHeatmapCell> heatmap;

  /// Dimension of the [trends].
  final StatisticsDimension trendDimension;

  /// Rising and falling entries of the [trendDimension].
  final StatisticsTrends trends;

  /// Records played for the first time.
  final List<StatisticsTopItem> discovered;

  /// Plays of the most played genres per week, month or year.
  final StatisticsGenreTrend genres;

  /// Usage of the livestreams.
  final List<StatisticsLivestreamUsage> livestreams;

  /// Share of the devices, which report their plays, or null, if unknown.
  final double? sharingShare;

  /// Initializes the report.
  StatisticsReport({
    required this.period,
    required this.summary,
    required this.timeline,
    required this.tops,
    required this.layout,
    required this.heatmap,
    this.trendDimension = StatisticsDimension.record,
    StatisticsTrends? trends,
    this.discovered = const [],
    StatisticsGenreTrend? genres,
    this.livestreams = const [],
    this.sharingShare,
  }) : trends = trends ?? StatisticsTrends(),
       genres = genres ?? StatisticsGenreTrend();
}
