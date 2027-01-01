import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Grid of the heatmap cells with a fixed height for all layouts. The cells
/// are colored in [levels] steps of the primary color, from little to much,
/// a legend below shows the steps. Each cell shows its values in a tooltip,
/// plays and listening time relative to the highest cell, since only a part of
/// the devices reports them.
class HeatmapGrid extends StatelessWidget {
  /// Number of color steps of cells with values.
  final int levels;

  /// Height of the grid without the labels and the legend.
  final double height;

  /// The cells with values, missing cells are empty.
  final List<StatisticsHeatmapCell> cells;

  /// Rows and columns of the grid.
  final HeatmapLayout layout;

  /// Metric the cells are colored by.
  final StatisticsMetric metric;

  /// Initializes the grid.
  const HeatmapGrid({
    super.key,
    required this.cells,
    required this.layout,
    required this.metric,
    this.levels = 5,
    this.height = 196,
  });

  /// Returns the rows of the grid. Years are taken from the cells.
  List<int> rows() => switch (layout) {
    HeatmapLayout.weekdayHour => [1, 2, 3, 4, 5, 6, 0],
    HeatmapLayout.monthWeekday => [for (var m = 1; m <= 12; m++) m],
    HeatmapLayout.yearMonth => ({for (var c in cells) c.row}.toList()..sort()),
  };

  /// Returns the columns of the grid.
  List<int> columns() => switch (layout) {
    HeatmapLayout.weekdayHour => [for (var h = 0; h < 24; h++) h],
    HeatmapLayout.monthWeekday => [1, 2, 3, 4, 5, 6, 0],
    HeatmapLayout.yearMonth => [for (var m = 1; m <= 12; m++) m],
  };

  /// Returns the step of the [value] between 0 (nothing) and [levels]
  /// relative to the [max] value.
  int level(double value, double max) => value <= 0 || max <= 0
      ? 0
      : (value / max * levels).ceil().clamp(1, levels);

  /// Returns the color of the [level] in the [colors].
  Color color(ColorScheme colors, int level) => level == 0
      ? colors.surfaceContainerLowest
      : colors.primary.withValues(alpha: level / levels);

  double _value(StatisticsHeatmapCell cell) => switch (metric) {
    StatisticsMetric.time => cell.listenedSeconds.toDouble(),
    StatisticsMetric.listeners => cell.averageListeners.roundToDouble(),
    StatisticsMetric.livestreamListeners =>
      cell.averageLivestreamListeners.roundToDouble(),
    _ => cell.plays.toDouble(),
  };

  String _format(AppLocalizations locales, double value, double max) =>
      switch (metric) {
        StatisticsMetric.plays ||
        StatisticsMetric.time => locales.shareOf(value, max),
        _ => locales.number(value.round()),
      };

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    var byKey = {for (var c in cells) (c.row, c.column): c};
    var max = cells.map(_value).fold<double>(0, (a, b) => b > a ? b : a);
    var maxPlays = cells.fold(0, (m, c) => c.plays > m ? c.plays : m);
    var maxSeconds = cells.fold(
      0,
      (m, c) => c.listenedSeconds > m ? c.listenedSeconds : m,
    );
    var rows = this.rows();

    Widget cell(int row, int column) {
      var data = byKey[(row, column)];
      return Expanded(
        // Keeps the tooltips of the cells apart, merged tooltips break the
        // accessibility tree on Windows.
        child: Semantics(
          container: true,
          child: Tooltip(
            message:
                '${locales.heatmapCellName(layout, row, column)}\n'
                '${locales.heatmapCell(locales.shareOf(data?.plays ?? 0, maxPlays), locales.shareOf(data?.listenedSeconds ?? 0, maxSeconds), locales.listeners(data?.averageListeners ?? 0))}\n'
                '${locales.heatmapLivestreamCell(locales.listeners(data?.averageLivestreamListeners ?? 0))}',
            child: Container(
              margin: const EdgeInsets.all(_gap),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(WkdShape.extraSmall),
                color: color(
                  colors,
                  data == null ? 0 : level(_value(data), max),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Column(
            children: [
              for (var row in rows)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: WkdSpace.s12,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            locales.heatmapRow(layout, row),
                            style: labelStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      for (var column in columns()) cell(row, column),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            const SizedBox(width: WkdSpace.s12),
            for (var column in columns())
              Expanded(
                child: Text(
                  layout == HeatmapLayout.weekdayHour && column % 3 != 0
                      ? ''
                      : locales.heatmapColumn(layout, column),
                  textAlign: TextAlign.center,
                  style: labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                ),
              ),
          ],
        ),
        const SizedBox(height: WkdSpace.s3),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(locales.legendLess, style: labelStyle),
            const SizedBox(width: WkdSpace.s2),
            for (var step = 0; step <= levels; step++)
              Semantics(
                container: true,
                child: Tooltip(
                  message: step == 0
                      ? _format(locales, 0, max)
                      : '${_format(locales, max * (step - 1) / levels, max)} – ${_format(locales, max * step / levels, max)}',
                  child: Container(
                    width: WkdSpace.s4,
                    height: WkdSpace.s4,
                    margin: const EdgeInsets.symmetric(horizontal: _gap),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(WkdShape.extraSmall),
                      color: color(colors, step),
                    ),
                  ),
                ),
              ),
            const SizedBox(width: WkdSpace.s2),
            Text(
              '${locales.legendMore} (${_format(locales, max, max)})',
              style: labelStyle,
            ),
          ],
        ),
      ],
    );
  }
}

/// Gap between the cells (a hairline, 0.0625rem).
const double _gap = WkdSpace.s1 / 4;
