import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';

/// Rising and falling entries side by side, each with the change of its plays
/// and the plays of the period before.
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
        const SizedBox(width: 24),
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
            Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(title, style: theme.textTheme.labelLarge?.merge(muted)),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty) Text('–', style: muted),
        for (var item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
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
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.plays >= item.previousPlays ? '+' : '−'}'
                      '${locales.number((item.plays - item.previousPlays).abs())}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFeatures: figures,
                      ),
                    ),
                    Text(
                      locales.trendPlays(
                        locales.number(item.plays),
                        locales.number(item.previousPlays),
                      ),
                      style: theme.textTheme.bodySmall
                          ?.merge(muted)
                          .copyWith(fontFeatures: figures),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
