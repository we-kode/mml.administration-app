import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Groups neighboring items of a list, whose rows form one block below the
/// header of the group.
class ListGrouping {
  /// Returns the items of the list.
  final ModelList? Function() items;

  /// Returns whether the groups are shown.
  final bool Function() isShown;

  /// Returns the group of an item.
  final String? Function(ModelBase item) groupOf;

  Expando<String> _groups = Expando();

  /// Initializes the grouping.
  ListGrouping({
    required this.items,
    required this.isShown,
    required this.groupOf,
  });

  /// Asks for the groups of the items again.
  void reset() => _groups = Expando();

  /// Returns the group of the [item], which is empty without one.
  String of(ModelBase item) => _groups[item] ??= groupOf(item) ?? '';

  /// Whether a group header is shown above the item at the [index].
  bool hasHeader(int index) {
    final item = items()![index];
    if (item == null || !isShown()) {
      return false;
    }

    final group = of(item);
    final previous = index == 0 ? null : items()![index - 1];
    return group.isNotEmpty &&
        (index == 0 || (previous != null && of(previous) != group));
  }

  /// Whether the item at the [index] belongs to a shown group.
  bool contains(int index) {
    final item = items()![index];
    return item != null && isShown() && of(item).isNotEmpty;
  }

  /// Whether the item at the [index] is the last one of its group.
  bool isLast(int index) =>
      index + 1 >= items()!.length || hasHeader(index + 1);

  /// Returns the height below the row at the [index]: a divider between plain
  /// rows, a small gap between the rows of a group block.
  double separator(int index) => !contains(index)
      ? 1
      : isLast(index)
      ? WkdSpace.s1
      : WkdSpace.s1 / 2;
}
