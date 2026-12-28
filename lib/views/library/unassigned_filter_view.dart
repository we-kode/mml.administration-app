import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/unassigned_filter.dart';

/// Filter of the entries of the catalog, which are used nowhere.
class UnassignedFilterView extends ListSubfilterView {
  final UnassignedFilter _filter;

  /// Initializes the view of the [filter].
  const UnassignedFilterView({super.key, required UnassignedFilter filter})
    : _filter = filter,
      super(filter: filter);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _filter,
    builder: (context, _) => FilterTagBar(
      tags: [
        FilterTagChip(
          label: AppLocalizations.of(context)!.unassigned,
          icon: Symbols.link_off,
          active: _filter.active,
          onPressed: () => _filter.active = !_filter.active,
          onCleared: () => _filter.active = false,
        ),
      ],
    ),
  );
}
