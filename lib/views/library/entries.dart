import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/toggle_filter_view.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/library/entries.dart';
import 'package:mml_admin/views/library/entry_edit.dart';
import 'package:provider/provider.dart';

/// List of the genres, artists or albums with their usages.
class LibraryEntriesView extends StatelessWidget {
  /// The shown section of the catalog.
  final LibrarySection section;

  /// Initializes the view.
  const LibraryEntriesView({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LibraryEntriesViewModel>(
      create: (context) => LibraryEntriesViewModel(section),
      builder: (context, _) {
        var vm = Provider.of<LibraryEntriesViewModel>(context, listen: false);

        return AsyncListView(
          loadData: vm.load,
          subfilter: ToggleFilterView(
            filter: vm.filter,
            label: AppLocalizations.of(context)!.unassigned,
            icon: Symbols.link_off,
          ),
          showAddButton: vm.canCreate,
          addItem: () => showSideSheet<bool>(
            context: context,
            builder: (context) =>
                LibraryEntryEditDialog(section: section, id: null),
          ),
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.delete(context, items)
              : null,
          editItem: (ModelBase item, Subfilter? subfilter) =>
              showSideSheet<bool>(
                context: context,
                reopen: true,
                builder: (context) => LibraryEntryEditDialog(
                  section: section,
                  id: (item as LibraryEntry).id,
                ),
              ),
        );
      },
    );
  }
}
