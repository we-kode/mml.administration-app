import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/models/common/toggle_filter.dart';

/// Tag of a list, which switches its only filter on and off.
class ToggleFilterView extends ListSubfilterView {
  final ToggleFilter _filter;

  /// Name of the filter.
  final String label;

  /// Icon of the filter.
  final IconData icon;

  /// Initializes the view of the [filter].
  const ToggleFilterView({
    super.key,
    required ToggleFilter filter,
    required this.label,
    required this.icon,
  }) : _filter = filter,
       super(filter: filter);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _filter,
    builder: (context, _) => FilterTagBar(
      tags: [
        FilterTagChip(
          label: label,
          icon: icon,
          active: _filter.active,
          onPressed: () => _filter.active = !_filter.active,
          onCleared: () => _filter.active = false,
        ),
      ],
    ),
  );
}
