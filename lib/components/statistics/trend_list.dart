import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Rising and falling entries side by side, each with the change of its plays
/// in percent.
class TrendList extends StatelessWidget {
  /// The shown trends.
  final StatisticsTrends trends;

  /// Initializes the list.
  const TrendList({super.key, required this.trends});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    if (trends.rising.isEmpty && trends.falling.isEmpty) {
      return Text(locales.trendsNone);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _column(
            context,
            locales.trendsRising,
            Symbols.trending_up,
            trends.rising,
          ),
        ),
        const SizedBox(width: WkdSpace.s6),
        Expanded(
          child: _column(
            context,
            locales.trendsFalling,
            Symbols.trending_down,
            trends.falling,
          ),
        ),
      ],
    );
  }

  Widget _column(
    BuildContext context,
    String title,
    IconData icon,
    List<StatisticsTopItem> items,
  ) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    var figures = const [FontFeature.tabularFigures()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: WkdSize.iconSmall,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: WkdSpace.s2),
            Text(title, style: theme.textTheme.labelLarge?.merge(muted)),
          ],
        ),
        const SizedBox(height: WkdSpace.s2),
        if (items.isEmpty) Text('–', style: muted),
        for (var item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: WkdSpace.s1),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        locales.itemName(item),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (item.detail != null)
                        Text(
                          item.detail!,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.merge(muted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: WkdSpace.s3),
                Text(
                  locales.trend(item),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFeatures: figures,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
