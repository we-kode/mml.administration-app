import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_state.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';

/// Line chart of the share of the genres in all plays per week, month or
/// year. The [selected] genre is highlighted, the other genres stay thin lines
/// for comparison.
class GenreTrendChart extends StatelessWidget {
  /// Height of the chart.
  final double height;

  /// The shown genres.
  final StatisticsGenreTrend trend;

  /// The highlighted genre.
  final StatisticsGenreSeries selected;

  /// Format of the first days of the buckets.
  final DateFormat dateFormat;

  /// Initializes the chart.
  const GenreTrendChart({
    super.key,
    required this.trend,
    required this.selected,
    required this.dateFormat,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    var count = trend.buckets.length;
    var labelStep = (count / 6).ceil().clamp(1, count < 1 ? 1 : count);
    LineChartBarData line(StatisticsGenreSeries genre) {
      var highlighted = genre == selected;
      return LineChartBarData(
        spots: [
          for (var i = 0; i < count; i++)
            FlSpot(i.toDouble(), trend.share(genre, i)),
        ],
        color: highlighted ? colors.primary : colors.outlineVariant,
        barWidth: highlighted ? 2 : 1,
        dotData: FlDotData(show: highlighted && count <= 12),
        belowBarData: BarAreaData(
          show: highlighted,
          color: colors.primary.withValues(alpha: WkdState.hover),
        ),
      );
    }

    var others = trend.genres.where((g) => g != selected);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          minX: 0,
          maxX: (count - 1).clamp(1, 1 << 30).toDouble(),
          // the highlighted genre is drawn last, so it lies on top
          lineBarsData: [for (var g in others) line(g), line(selected)],
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(locales.percent(value), style: labelStyle),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  var index = value.toInt();
                  if (value % 1 != 0 ||
                      index >= count ||
                      index % labelStep != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      dateFormat.format(trend.buckets[index]),
                      style: labelStyle,
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (var spot in spots)
                  spot.barIndex != others.length
                      ? null
                      : LineTooltipItem(
                          '${dateFormat.format(trend.buckets[spot.x.toInt()])}\n'
                          '${selected.name}: ${locales.percent(spot.y)} · '
                          '${locales.number(selected.plays[spot.x.toInt()])} '
                          '${locales.kpiPlays}',
                          TextStyle(color: colors.onInverseSurface),
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
