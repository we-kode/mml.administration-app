import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/common/model_base.dart';

/// Function, which runs an action on the passed [itemIdentifiers].
///
/// This function should return a [Future], that either resolves with true
/// after successful operation or false on cancel. The list will reload the
/// data starting from beginning, if true will be returned.
typedef ActionPerformedFunction =
    Future<bool> Function<T>(List<T> itemIdentifiers);

/// Action on the selected items of a list, which the selection bar and the
/// context menu offer with its [icon] and [label].
class ItemAction {
  /// Icon of the action.
  final IconData icon;

  /// Name of the action.
  final String label;

  /// Runs the action on the items.
  final ActionPerformedFunction run;

  /// Whether the action is offered for an item. Without it, it is offered
  /// for all items; for several items, if it is offered for one of them.
  final bool Function(ModelBase item)? offeredFor;

  /// Initializes the action.
  const ItemAction({
    required this.icon,
    required this.label,
    required this.run,
    this.offeredFor,
  });
}
