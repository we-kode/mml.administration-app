import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Navigation of the pages of one area between the main navigation and the
/// content, with group titles between the pages and a divider to the main
/// navigation.
class SubNavigation extends StatelessWidget {
  /// Group titles, see [title], and [NavigationDrawerDestination]s.
  final List<Widget> children;

  /// Index of the selected destination or null, if none is selected.
  final int? selectedIndex;

  /// Called with the index of the chosen destination.
  final ValueChanged<int> onDestinationSelected;

  /// Initializes the navigation.
  const SubNavigation({
    super.key,
    required this.children,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  /// Creates the title of a group of destinations, with a dot, if the group
  /// has a [badge].
  static Widget title(BuildContext context, String text, {bool badge = false}) {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s6,
        WkdSpace.s4,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (badge) ...[
            const SizedBox(width: WkdSpace.s2),
            const Badge(smallSize: WkdSpace.s2),
          ],
        ],
      ),
    );
  }

  /// Creates the label of a destination, which is shortened with an
  /// ellipsis to the width of the navigation. Its tooltip shows the
  /// [tooltip] or else the full [text].
  static Widget label(String text, {String? tooltip}) => Tooltip(
    message: tooltip ?? text,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _labelWidth),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const VerticalDivider(width: 1),
        DrawerTheme(
          data: const DrawerThemeData(
            width: _width,
            shape: RoundedRectangleBorder(),
          ),
          child: NavigationDrawer(
            selectedIndex: selectedIndex,
            tilePadding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
            onDestinationSelected: onDestinationSelected,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Width of the navigation (14rem).
const double _width = WkdSpace.s4 * 14;

/// Largest width of a label: the navigation without the paddings of the
/// destination and its icon.
const double _labelWidth = _width - WkdSpace.s4 * 5;
