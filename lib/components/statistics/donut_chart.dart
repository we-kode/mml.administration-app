import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Donut chart of the shares of a whole with the sum in its center and a
/// legend, which names each part with its number and share. A [compact] chart
/// uses small text; without [showRing] or [showLegend] only the other part is
/// shown, e.g. in the two places of a key figure tile.
class DonutChart extends StatelessWidget {
  /// Parts of the whole with their label, number and color.
  final List<({String label, int value, Color color})> parts;

  /// Whether the text is small, e.g. in a key figure tile.
  final bool compact;

  /// Whether the ring is shown. Without legend it fills the available space.
  final bool showRing;

  /// Whether the legend is shown.
  final bool showLegend;

  /// Whether only the shares are shown, e.g. if the numbers are incomplete.
  final bool sharesOnly;

  /// Initializes the chart.
  const DonutChart({
    super.key,
    required this.parts,
    this.compact = false,
    this.showRing = true,
    this.showLegend = true,
    this.sharesOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    var l = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var total = parts.fold(0, (sum, part) => sum + part.value);
    if (total == 0) {
      return Text(l.noData);
    }

    var style = compact
        ? theme.textTheme.bodySmall
        : theme.textTheme.bodyMedium;
    var legend = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: compact ? 0 : WkdSpace.s2,
      children: [
        for (var part in parts)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: WkdSize.iconSmall / 2,
                height: WkdSize.iconSmall / 2,
                decoration: BoxDecoration(
                  color: part.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: WkdSpace.s2),
              Text(part.label, style: style),
              SizedBox(width: compact ? WkdSpace.s2 : WkdSpace.s3),
              Text(
                sharesOnly
                    ? l.percent(part.value / total)
                    : '${l.number(part.value)} · ${l.percent(part.value / total)}',
                style: style?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
      ],
    );
    if (!showRing) {
      // a narrow place shrinks the legend instead of cutting it
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.topStart,
        child: legend,
      );
    }

    var ring = showLegend
        ? SizedBox.square(dimension: WkdSpace.s4 * 8, child: _ring(l, theme))
        : AspectRatio(aspectRatio: 1, child: _ring(l, theme));
    if (!showLegend) {
      return ring;
    }

    return Wrap(
      spacing: WkdSpace.s6,
      runSpacing: WkdSpace.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [ring, legend],
    );
  }

  // the ring fills its box, a quarter of its diameter thick
  Widget _ring(AppLocalizations l, ThemeData theme) => LayoutBuilder(
    builder: (context, constraints) {
      var size = constraints.biggest.shortestSide;
      var thickness = size / 4;
      return Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              centerSpaceRadius: size / 2 - thickness,
              sectionsSpace: WkdSpace.s1 / 2,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                for (var part in parts)
                  if (part.value > 0)
                    PieChartSectionData(
                      value: part.value.toDouble(),
                      color: part.color,
                      radius: thickness,
                      showTitle: false,
                    ),
              ],
            ),
          ),
          if (!sharesOnly)
            Text(
              l.number(parts.fold(0, (sum, part) => sum + part.value)),
              style: compact
                  ? theme.textTheme.labelMedium
                  : theme.textTheme.titleMedium,
            ),
        ],
      );
    },
  );
}
