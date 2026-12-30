import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the horizontal lines of a line chart.
FlGridData chartGrid(ColorScheme colors) => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) =>
      FlLine(color: colors.outlineVariant, strokeWidth: 1),
);

/// Returns the axes of a line chart with the labels, which [left] returns for
/// a value and [bottom] for the index of a point. Null hides a label.
FlTitlesData chartAxes(
  ThemeData theme, {
  required String? Function(double value) left,
  required String? Function(int index) bottom,
}) {
  var style = theme.textTheme.labelSmall?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
  Widget label(TitleMeta meta, String? text) => text == null
      ? const SizedBox.shrink()
      : SideTitleWidget(
          meta: meta,
          child: Text(text, style: style),
        );
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 40,
        getTitlesWidget: (value, meta) => label(meta, left(value)),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        reservedSize: 28,
        getTitlesWidget: (value, meta) =>
            label(meta, value % 1 != 0 ? null : bottom(value.toInt())),
      ),
    ),
  );
}
