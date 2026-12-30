import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/models/library/unassigned_filter.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/library/library_section.dart';

/// View model of the list of the genres, artists or albums.
class LibraryEntriesViewModel extends ChangeNotifier {
  /// The shown section of the catalog.
  final LibrarySection section;

  final LibraryService _service;

  /// Filter of the unused entries.
  final UnassignedFilter filter = UnassignedFilter();

  /// Initializes the view model of the [section] with the [service] to use.
  LibraryEntriesViewModel(this.section, {LibraryService? service})
    : _service = service ?? LibraryService.getInstance();

  /// Whether entries can be added.
  bool get canCreate => PermissionService.getInstance().can([section.create]);

  /// Whether unused entries can be deleted.
  bool get canDelete => PermissionService.getInstance().can([section.delete]);

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  /// Loads a chunk of the entries.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    Subfilter? subfilter,
  }) => _service.list(
    section,
    filter: filter,
    offset: offset,
    take: take,
    unassigned: this.filter.active,
  );

  /// Deletes the unused entries of the [items] after the admin confirmed it.
  /// Returns whether the list has to be loaded again.
  Future<bool> delete<T>(BuildContext context, List<T> items) async {
    var locales = AppLocalizations.of(context)!;
    var ids = [
      for (var item in items.whereType<LibraryEntry>())
        if (item.isDeletable) item.id,
    ];
    if (ids.isEmpty || !await showDeleteDialog(context)) {
      return false;
    }

    try {
      var used = await withProgress(() => _service.delete(section, ids));
      if (used.isNotEmpty) {
        MessengerService.getInstance().showMessage(
          '${used.first.name}: '
          '${locales.stillUsed(locales.entryUsage(used.first))}',
        );
      }
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }
}
