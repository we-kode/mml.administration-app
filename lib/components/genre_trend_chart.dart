import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';

/// Small line charts side by side, one per genre, with the share of the genre
/// in all plays per week, month or year. All charts use the same scale.
class GenreTrendChart extends StatelessWidget {
  /// Width of the chart of a genre.
  final double width;

  /// Height of the line of a genre.
  final double height;

  /// The shown genres.
  final StatisticsGenreTrend trend;

  /// Format of the first days of the buckets.
  final DateFormat dateFormat;

  /// Initializes the charts.
  const GenreTrendChart({
    super.key,
    required this.trend,
    required this.dateFormat,
    this.width = 240,
    this.height = 96,
  });

  @override
  Widget build(BuildContext context) {
    var max = 0.0;
    for (var genre in trend.genres) {
      for (var i = 0; i < trend.buckets.length; i++) {
        var share = trend.share(genre, i);
        max = share > max ? share : max;
      }
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (var genre in trend.genres)
          _genre(context, genre, max == 0 ? 1 : max),
      ],
    );
  }

  Widget _genre(BuildContext context, StatisticsGenreSeries genre, double max) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  genre.name,
                  style: theme.textTheme.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                locales.percent(trend.totalShare(genre)),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: height,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: max,
                minX: 0,
                maxX: (trend.buckets.length - 1).clamp(1, 1 << 30).toDouble(),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < trend.buckets.length; i++)
                        FlSpot(i.toDouble(), trend.share(genre, i)),
                    ],
                    color: colors.primary,
                    barWidth: 2,
                    dotData: FlDotData(show: trend.buckets.length <= 12),
                    belowBarData: BarAreaData(
                      show: true,
                      color: colors.primary.withValues(alpha: 0.08),
                    ),
                  ),
                ],
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: max / 2,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: colors.outlineVariant, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => colors.inverseSurface,
                    getTooltipItems: (spots) => [
                      for (var spot in spots)
                        LineTooltipItem(
                          '${dateFormat.format(trend.buckets[spot.x.toInt()])}\n'
                          '${locales.percent(spot.y)} · '
                          '${locales.number(genre.plays[spot.x.toInt()])} '
                          '${locales.kpiPlays}',
                          TextStyle(color: colors.onInverseSurface),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
