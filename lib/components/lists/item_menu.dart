import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/lists/undeletable_hint.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Shows the menu of an [item] of a list at the global [position] and returns
/// the chosen action or null: the own actions of the item, opening, selecting,
/// the [actions] and deleting it. Null callbacks hide their entries; an item,
/// which cannot be deleted, tells why, if the list [offersDelete].
Future<VoidCallback?> showItemMenu(
  BuildContext context, {
  required ModelBase item,
  required Offset position,
  required List<ItemAction> actions,
  required void Function(ItemAction action) onAction,
  required bool offersDelete,
  VoidCallback? onOpen,
  VoidCallback? onSelect,
  VoidCallback? onDelete,
}) {
  final locales = AppLocalizations.of(context)!;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
  final own = item.getItemActions(context);

  PopupMenuItem<VoidCallback> entry(
    IconData icon,
    String label,
    VoidCallback action, {
    Color? color,
  }) => PopupMenuItem(
    value: action,
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: WkdSpace.s3),
        Text(label, style: TextStyle(color: color)),
      ],
    ),
  );

  return showMenu<VoidCallback>(
    context: context,
    position: RelativeRect.fromRect(
      overlay.globalToLocal(position) & Size.zero,
      Offset.zero & overlay.size,
    ),
    items: [
      for (var (icon, label, action) in own) entry(icon, label, action),
      if (own.isNotEmpty && (onOpen != null || onSelect != null))
        const PopupMenuDivider(),
      if (onOpen != null) entry(Symbols.edit, locales.edit, onOpen),
      if (onSelect != null) entry(Symbols.check_box, locales.select, onSelect),
      if (actions.isNotEmpty) const PopupMenuDivider(),
      for (var action in actions)
        entry(action.icon, action.label, () => onAction(action)),
      if (onDelete != null) ...[
        const PopupMenuDivider(),
        entry(
          Symbols.delete,
          locales.remove,
          onDelete,
          color: Theme.of(context).colorScheme.error,
        ),
      ] else if (offersDelete)
        if (item.getUndeletableReason(context) case var reason?) ...[
          const PopupMenuDivider(),
          PopupMenuItem(enabled: false, child: UndeletableHint(reason: reason)),
        ],
    ],
  );
}
