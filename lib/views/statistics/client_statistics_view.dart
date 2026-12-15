import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/kpi_tile.dart';
import 'package:mml_admin/extensions/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/client_statistics.dart';
import 'package:mml_admin/models/statistics/client_statistics_day.dart';

/// Key figures and course of the registered clients: total and active clients
/// as lines, registered and deleted clients as bars.
class ClientStatisticsView extends StatelessWidget {
  /// Numbers of the clients in the period.
  final ClientStatistics statistics;

  /// Whether the period is summed up per year.
  final bool yearly;

  /// Initializes the view.
  const ClientStatisticsView({
    super.key,
    required this.statistics,
    this.yearly = false,
  });

  @override
  Widget build(BuildContext context) {
    var l = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var points = statistics.points(yearly: yearly);
    var since = statistics.countedSince;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            KpiTile(
              icon: Symbols.devices,
              label: l.clientsTotal,
              description: l.clientsTotalInfo,
              value: l.number(statistics.total),
            ),
            KpiTile(
              icon: Symbols.mobile_check,
              label: l.clientsActive,
              description: l.clientsActiveInfo(statistics.activeDays),
              value: l.number(statistics.active),
            ),
            KpiTile(
              icon: Symbols.add_to_home_screen,
              label: l.clientsRegistered,
              description: l.clientsRegisteredInfo,
              value: l.number(statistics.registered),
            ),
            KpiTile(
              icon: Symbols.mobile_cancel,
              label: l.clientsDeleted,
              description: l.clientsDeletedInfo,
              value: l.number(
                statistics.deletedByAdmin + statistics.deletedByClient,
              ),
              note: l.clientsDeletedNote(
                statistics.deletedByAdmin,
                statistics.deletedByClient,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          since == null
              ? l.clientsCountedSinceUnknown
              : l.clientsCountedSince(
                  DateFormat.yMd(l.localeName).format(since),
                ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (points.isNotEmpty) ...[
          const SizedBox(height: 16),
          _legend(context, [
            (colors.primary, l.clientsTotal),
            (colors.tertiary, l.clientsActivePerDay),
          ]),
          const SizedBox(height: 8),
          _lines(context, points),
          const SizedBox(height: 16),
          _legend(context, [
            (colors.primary, l.clientsRegistered),
            (colors.error, l.clientsDeletedByAdmin),
            (colors.secondary, l.clientsDeletedByClient),
          ]),
          const SizedBox(height: 8),
          _bars(context, points),
        ],
      ],
    );
  }

  DateFormat _dateFormat(AppLocalizations l) =>
      yearly ? DateFormat.y(l.localeName) : DateFormat.Md(l.localeName);

  FlTitlesData _titles(BuildContext context, List<ClientStatisticsDay> points) {
    var l = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    var step = (points.length / 8).ceil().clamp(1, points.length);
    return FlTitlesData(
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
                  child: Text(l.number(value), style: style),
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
            if (value % 1 != 0 || index % step != 0 || index >= points.length) {
              return const SizedBox.shrink();
            }
            return SideTitleWidget(
              meta: meta,
              child: Text(
                _dateFormat(l).format(points[index].date),
                style: style,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _lines(BuildContext context, List<ClientStatisticsDay> points) {
    var l = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    LineChartBarData line(Color color, int Function(ClientStatisticsDay) of) =>
        LineChartBarData(
          spots: [
            for (var i = 0; i < points.length; i++)
              FlSpot(i.toDouble(), of(points[i]).toDouble()),
          ],
          color: color,
          barWidth: 2,
          dotData: FlDotData(show: points.length <= 31),
        );
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0,
          lineBarsData: [
            line(colors.primary, (d) => d.total),
            line(colors.tertiary, (d) => d.active),
          ],
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, points),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (var spot in spots)
                  LineTooltipItem(
                    spot.barIndex == 0
                        ? '${_dateFormat(l).format(points[spot.x.toInt()].date)}\n'
                              '${l.clientsTotal}: ${l.number(spot.y)}'
                        : '${l.clientsActivePerDay}: ${l.number(spot.y)}',
                    TextStyle(color: colors.onInverseSurface),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bars(BuildContext context, List<ClientStatisticsDay> points) {
    var l = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    var width = points.length > 60 ? 2.0 : 6.0;
    return SizedBox(
      height: 160,
      child: BarChart(
        BarChartData(
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].registered.toDouble(),
                    color: colors.primary,
                    width: width,
                  ),
                  BarChartRodData(
                    toY: -points[i].deleted.toDouble(),
                    width: width,
                    rodStackItems: [
                      BarChartRodStackItem(
                        -points[i].deletedByAdmin.toDouble(),
                        0,
                        colors.error,
                      ),
                      BarChartRodStackItem(
                        -points[i].deleted.toDouble(),
                        -points[i].deletedByAdmin.toDouble(),
                        colors.secondary,
                      ),
                    ],
                  ),
                ],
              ),
          ],
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, points),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItem: (group, _, _, _) {
                var day = points[group.x];
                return BarTooltipItem(
                  '${_dateFormat(l).format(day.date)}\n'
                  '${l.clientsRegistered}: ${l.number(day.registered)}\n'
                  '${l.clientsDeletedByAdmin}: ${l.number(day.deletedByAdmin)}\n'
                  '${l.clientsDeletedByClient}: ${l.number(day.deletedByClient)}',
                  TextStyle(color: colors.onInverseSurface),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _legend(BuildContext context, List<(Color, String)> entries) {
    var theme = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (var (color, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(label, style: theme.textTheme.labelMedium),
            ],
          ),
      ],
    );
  }
}
