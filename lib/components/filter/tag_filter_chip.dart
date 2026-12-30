import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/view_models/common/tag_filter.dart';

/// Tag of the filter [identifier] of a list, which lets the admin choose its
/// values from the ones [load] returns or, without it, switches the filter.
class TagFilterChip extends StatelessWidget {
  /// View model of the filters.
  final TagFilterViewModel viewModel;

  /// Identifier of the filter.
  final String identifier;

  /// Name of the filter.
  final String label;

  /// Icon of the filter.
  final IconData icon;

  /// Loads the values, which can be chosen.
  final LoadDataFunction? load;

  /// Changes the filter in place of choosing values or switching it.
  final VoidCallback? onPressed;

  /// Chosen value of the active filter in place of the number of values.
  final String? value;

  /// Initializes the tag.
  const TagFilterChip({
    super.key,
    required this.viewModel,
    required this.identifier,
    required this.label,
    required this.icon,
    this.load,
    this.onPressed,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final filter = viewModel.tagFilter;
    final values = filter[identifier];
    return FilterTagChip(
      label: label,
      icon: icon,
      active: filter.isNotEmpty(identifier),
      excluded: filter.isInverted(identifier),
      value:
          value ??
          (values is List && values.isNotEmpty ? '${values.length}' : null),
      onPressed: onPressed ?? () => _change(context),
      onCleared: () => viewModel.clear(identifier),
    );
  }

  Future<void> _change(BuildContext context) async {
    final filter = viewModel.tagFilter;
    final load = this.load;
    if (load == null) {
      await viewModel.updateFilter(identifier, !(filter[identifier] as bool));
      return;
    }

    final selected = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => AsyncSelectListDialog(
        loadData: load,
        initialSelected: filter[identifier],
        initialExcluded: filter.isInverted(identifier),
      ),
    );
    if (selected case (List<dynamic> values, bool excluded)) {
      await viewModel.updateFilter(identifier, values, inverted: excluded);
    }
  }
}
