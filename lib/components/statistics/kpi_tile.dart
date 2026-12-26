import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Height of the label, the value and the note of a tile.
const double _chartSize = WkdSpace.s4 * 4.75;

/// Tile with a key figure, its label and a note, e.g. the change to the
/// period before. A tooltip describes the key figure. All tiles have the same
/// size.
class KpiTile extends StatelessWidget {
  /// Width of the tile.
  final double width;

  /// Label of the key figure.
  final String label;

  /// Formatted value of the key figure.
  final String value;

  /// Note below the value or null, if there is none. The space of the note is
  /// kept, so all tiles have the same height.
  final String? note;

  /// Icon of the key figure.
  final IconData icon;

  /// Description of the key figure shown in the tooltip.
  final String description;

  /// Exact value shown in the tooltip, if [value] is shortened.
  final String? exact;

  /// Share between 0 and 1 shown as ring next to the value or null.
  final double? share;

  /// Course of the key figure in the period shown as line next to the value
  /// or null.
  final List<double>? trend;

  /// Chart shown in place of the value and the note or null.
  final Widget? content;

  /// Chart shown at the right side over the height of the tile or null.
  final Widget? chart;

  /// Initializes the tile.
  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.description,
    this.note,
    this.exact,
    this.share,
    this.trend,
    this.content,
    this.chart,
    this.width = 208,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var muted = TextStyle(color: colors.onSurfaceVariant);
    return Tooltip(
      message: exact == null || exact == value
          ? '$label\n$description'
          : '$label: $exact\n$description',
      constraints: const BoxConstraints(maxWidth: 320),
      child: SizedBox(
        width: width,
        child: Card.filled(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(WkdSpace.s4),
            child: _withChart(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        icon,
                        size: WkdSize.iconSmall,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: WkdSpace.s2),
                      Expanded(
                        child: Text(
                          label,
                          style: theme.textTheme.labelLarge?.merge(muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: WkdSpace.s2),
                  if (content != null)
                    // as high as the value and the note of the other tiles
                    SizedBox(height: WkdSpace.s12, child: content)
                  else ...[
                    SizedBox(
                      height: WkdSpace.s8,
                      child: Row(
                        spacing: WkdSpace.s2,
                        children: [
                          Expanded(
                            child: Text(
                              value,
                              style: theme.textTheme.headlineSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (share case var share?)
                            SizedBox.square(
                              dimension: WkdSpace.s6,
                              child: CircularProgressIndicator(
                                value: share.clamp(0, 1).toDouble(),
                                strokeWidth: WkdSpace.s1,
                                backgroundColor: colors.surfaceContainerHighest,
                              ),
                            )
                          else if (trend case var trend? when trend.length > 1)
                            SizedBox(
                              width: WkdSpace.s16,
                              child: _sparkline(trend, colors.primary),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      note ?? '',
                      style: theme.textTheme.bodySmall?.merge(muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // the chart is as high as the label, the value and the note
  Widget _withChart(Widget body) => chart == null
      ? body
      : Row(
          spacing: WkdSpace.s3,
          children: [
            Expanded(child: body),
            SizedBox.square(dimension: _chartSize, child: chart),
          ],
        );

  Widget _sparkline(List<double> values, Color color) => LineChart(
    LineChartData(
      minY: 0,
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (var i = 0; i < values.length; i++)
              FlSpot(i.toDouble(), values[i]),
          ],
          color: color,
          barWidth: 1.5,
          isCurved: true,
          preventCurveOverShooting: true,
          dotData: const FlDotData(show: false),
        ),
      ],
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: const FlTitlesData(show: false),
      lineTouchData: const LineTouchData(enabled: false),
    ),
    duration: Duration.zero,
  );
}
