import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Horizontally scrolling bar of the filter [tags] of a list, which starts
/// with the [leading] widgets and the button to remove all filters.
class FilterTagBar extends StatelessWidget {
  /// Widgets in front of the filters, like the number of the shown items.
  final List<Widget> leading;

  /// The filter tags.
  final List<Widget> tags;

  /// Removes all filters; the button is hidden while it is `null`.
  final VoidCallback? onClear;

  /// Initializes the bar.
  const FilterTagBar({
    super.key,
    required this.tags,
    this.leading = const [],
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: MouseDragScroll(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: WkdSpace.s2,
            children: [
              ...leading,
              if (onClear != null)
                // Not higher than the chips, so the bar keeps its height.
                IconButton(
                  iconSize: WkdSize.iconSmall,
                  padding: const EdgeInsets.all(WkdSpace.s1),
                  constraints: const BoxConstraints(),
                  onPressed: onClear,
                  icon: const Icon(Symbols.filter_list_off),
                  tooltip: AppLocalizations.of(context)!.removeAllFilters,
                ),
              ...tags,
            ],
          ),
        ),
      ),
    );
  }
}
