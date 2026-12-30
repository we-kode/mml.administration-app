import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_state.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';

/// Line chart of one metric per day or, in yearly periods, per year. Plays
/// and listening time are shown relative to the highest value, since only a
/// part of the devices reports them.
class TimelineChart extends StatelessWidget {
  /// The shown period.
  final StatisticsPeriod period;

  /// Counters of all days or years of the [period].
  final List<StatisticsTimelinePoint> points;

  /// The shown metric.
  final StatisticsMetric metric;

  /// Height of the chart.
  final double height;

  /// Initializes the chart.
  const TimelineChart({
    super.key,
    required this.period,
    required this.points,
    required this.metric,
    this.height = 180,
  });

  bool get _relative =>
      metric == StatisticsMetric.plays || metric == StatisticsMetric.time;

  double _raw(StatisticsTimelinePoint point) => switch (metric) {
    StatisticsMetric.time => point.listenedSeconds.toDouble(),
    StatisticsMetric.listeners => point.activeListeners.roundToDouble(),
    StatisticsMetric.livestreamListeners =>
      point.livestreamListeners.roundToDouble(),
    _ => point.plays.toDouble(),
  };

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var data = points;
    var max = data.map(_raw).fold<double>(0, (a, b) => b > a ? b : a);
    // relative values in percent of the highest one
    double value(StatisticsTimelinePoint point) =>
        !_relative ? _raw(point) : (max == 0 ? 0 : _raw(point) / max * 100);
    String format(double value) =>
        _relative ? locales.shareOf(value, 100) : locales.number(value);
    var dateFormat = period.yearly
        ? DateFormat.y(locales.localeName)
        : DateFormat.Md(locales.localeName);
    var labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    var labelStep = (data.length / 8).ceil().clamp(1, data.length);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: _relative ? 100 : null,
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), value(data[i])),
              ],
              color: colors.primary,
              barWidth: 2,
              isCurved: false,
              dotData: FlDotData(show: data.length <= 31),
              belowBarData: BarAreaData(
                show: true,
                color: colors.primary.withValues(alpha: WkdState.hover),
              ),
            ),
          ],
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
                getTitlesWidget: (value, meta) => value % 1 != 0
                    ? const SizedBox.shrink()
                    : SideTitleWidget(
                        meta: meta,
                        child: Text(format(value), style: labelStyle),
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
                  if (value % 1 != 0 || index % labelStep != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      dateFormat.format(data[index].date),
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
                  LineTooltipItem(
                    '${dateFormat.format(data[spot.x.toInt()].date)}\n'
                    '${format(value(data[spot.x.toInt()]))}',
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
