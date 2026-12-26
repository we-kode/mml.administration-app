import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/extensions/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/types/statistics_metric.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Ranked list with a bar per entry, whose length shows the [metric] relative
/// to the first entry. Ranked by the skip rate, each entry also shows its
/// skips and plays.
class TopList extends StatelessWidget {
  /// The ranked entries.
  final List<StatisticsTopItem> items;

  /// The metric the entries are ranked by.
  final StatisticsMetric metric;

  /// Initializes the list.
  const TopList({super.key, required this.items, required this.metric});

  num _value(StatisticsTopItem item) => switch (metric) {
    StatisticsMetric.time => item.listenedSeconds,
    StatisticsMetric.skipRate => item.skipRate,
    _ => item.plays,
  };

  String _format(AppLocalizations locales, StatisticsTopItem item) =>
      switch (metric) {
        StatisticsMetric.time => locales.duration(item.listenedSeconds),
        StatisticsMetric.skipRate => locales.percent(item.skipRate),
        _ => locales.number(item.plays),
      };

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var first = items.isEmpty ? 0 : _value(items.first);
    var max = first > 0 ? first : 1;

    return Column(
      children: [
        for (var (index, item) in items.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: WkdSpace.s1),
            child: Row(
              children: [
                SizedBox(
                  width: WkdSpace.s8,
                  child: Text(
                    '${index + 1}.',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        locales.itemName(item),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (item.detail != null ||
                          item.variants > 1 ||
                          metric == StatisticsMetric.skipRate)
                        Text(
                          [
                            if (item.detail != null) item.detail!,
                            if (item.variants > 1)
                              locales.variantsCount(item.variants),
                            if (metric == StatisticsMetric.skipRate)
                              '${locales.number(item.skips)} / '
                                  '${locales.number(item.plays)} '
                                  '${locales.kpiPlays}',
                          ].join(' · '),
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: WkdSpace.s3),
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: (_value(item) / max).clamp(0.02, 1),
                      child: Container(
                        height: WkdSpace.s3,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(WkdShape.extraSmall),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: WkdSpace.s3),
                SizedBox(
                  width: WkdSpace.s4 * 6,
                  child: Text(
                    _format(locales, item),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
