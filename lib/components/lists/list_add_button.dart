import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/expandable_fab.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Main action of a list in the page header: a filled button to add an item
/// or, with [subactions], a split button running the first one with a menu of
/// all of them.
class ListAddButton extends StatelessWidget {
  /// Name of the action, the add label by default.
  final String? label;

  /// Adds an item. Null disables the button.
  final VoidCallback? onAdd;

  /// Actions of the split button.
  final List<ActionButton> subactions;

  /// Runs one of the [subactions].
  final void Function(ActionButton action) onSubaction;

  /// Initializes the button.
  const ListAddButton({
    super.key,
    required this.onAdd,
    required this.onSubaction,
    this.subactions = const [],
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var name = Text(label ?? locales.add);
    if (subactions.isEmpty) {
      return FilledButton.tonalIcon(
        onPressed: onAdd,
        icon: const Icon(Symbols.add),
        label: name,
      );
    }

    const full = Radius.circular(WkdShape.full);
    const inner = Radius.circular(WkdShape.extraSmall);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: WkdSpace.s1 / 2,
      children: [
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.horizontal(left: full, right: inner),
            ),
          ),
          onPressed: subactions.first.onPressed == null
              ? null
              : () => onSubaction(subactions.first),
          icon: subactions.first.icon,
          label: name,
        ),
        MenuAnchor(
          menuChildren: [
            for (var action in subactions)
              MenuItemButton(
                leadingIcon: action.icon,
                onPressed: action.onPressed == null
                    ? null
                    : () => onSubaction(action),
                child: Text(action.label ?? ''),
              ),
          ],
          builder: (context, controller, _) => FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size(WkdSpace.s8, WkdSize.control),
              padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.horizontal(left: inner, right: full),
              ),
            ),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
            child: Tooltip(
              message: locales.moreActions,
              child: const Icon(Symbols.arrow_drop_down),
            ),
          ),
        ),
      ],
    );
  }
}
