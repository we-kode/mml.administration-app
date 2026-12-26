import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Bar of the multi select mode of a list with the [count] of the selected
/// items, the button selecting all loaded items and the [actions] on the
/// selected items at its end.
class ListSelectionBar extends StatelessWidget {
  /// Number of the selected items.
  final int count;

  /// Leaves the multi select mode.
  final VoidCallback onCancel;

  /// Selects all loaded items.
  final VoidCallback onSelectLoaded;

  /// Actions on the selected items.
  final List<Widget> actions;

  /// Initializes the bar.
  const ListSelectionBar({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onSelectLoaded,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    return Container(
      height: WkdSpace.s12,
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: colors.onSecondaryContainer),
        child: Row(
          children: [
            IconButton(
              onPressed: onCancel,
              icon: const Icon(Symbols.close),
              tooltip: locales.cancel,
            ),
            const SizedBox(width: WkdSpace.s1),
            // The number and the button share the line of their texts.
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: WkdSpace.s2,
              children: [
                Text(
                  locales.selectedCount(count),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSecondaryContainer,
                  ),
                  onPressed: onSelectLoaded,
                  child: Text(locales.selectLoaded),
                ),
              ],
            ),
            const Spacer(),
            ...actions,
          ],
        ),
      ),
    );
  }
}
