import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/view_models/records/record_tag_filter.dart';
import 'package:provider/provider.dart';

/// Tag filters for the records view.
class RecordTagFilter extends ListSubfilterView {
  /// Whether the filters of servers with synchronization are shown.
  final bool isSyncSupported;

  /// Initializes the [RecordTagFilter].
  RecordTagFilter({
    super.key,
    DateTime? startDate,
    DateTime? endDate,
    bool isFolderView = false,
    this.isSyncSupported = true,
  }) : super(
         filter: ID3TagFilter(
           startDate: startDate,
           endDate: endDate,
           isFolderView: isFolderView,
         ),
       );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordTagFilterViewModel>(
      create: (context) => RecordTagFilterViewModel(filter as ID3TagFilter),
      builder: (context, _) {
        var locales = AppLocalizations.of(context)!;

        return Consumer<RecordTagFilterViewModel>(
          builder: (context, vm, _) => FilterTagBar(
            onClear: vm.tagFilter.hasFilters ? vm.clearFilters : null,
            tags: [
              _tag(
                context,
                vm,
                ID3TagFilters.folderView,
                locales.folder,
                Symbols.folder,
              ),
              if (!(filter as ID3TagFilter).isGrouped)
                _tag(
                  context,
                  vm,
                  ID3TagFilters.date,
                  locales.date,
                  Symbols.calendar_month,
                ),
              _tag(
                context,
                vm,
                ID3TagFilters.artists,
                locales.artist,
                Symbols.person,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.genres,
                locales.genre,
                Symbols.genres,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.albums,
                locales.album,
                Symbols.library_music,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.languages,
                locales.language,
                Symbols.translate,
              ),
              _tag(
                context,
                vm,
                ID3TagFilters.groups,
                locales.groups,
                Symbols.vibration,
              ),
              if (isSyncSupported) ...[
                _tag(
                  context,
                  vm,
                  ID3TagFilters.unassigned,
                  locales.unassigned,
                  Symbols.label_off,
                ),
                _tag(
                  context,
                  vm,
                  ID3TagFilters.instances,
                  locales.recordsOfInstance,
                  Symbols.hub,
                ),
                _tag(
                  context,
                  vm,
                  ID3TagFilters.syncStates,
                  locales.syncState,
                  Symbols.sync,
                ),
              ],
              if (vm.hasBackup)
                _tag(
                  context,
                  vm,
                  ID3TagFilters.backupStates,
                  locales.backup,
                  Symbols.backup,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Creates the filter tag of the given [identifier].
  Widget _tag(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String identifier,
    String label,
    IconData icon,
  ) {
    final isActive = vm.tagFilter.isNotEmpty(identifier);
    return FilterTagChip(
      label: label,
      icon: icon,
      active: isActive,
      excluded: vm.tagFilter.isInverted(identifier),
      value: isActive ? _value(context, vm, identifier) : null,
      onPressed: () => identifier == ID3TagFilters.date
          ? _handleDateFilter(context, vm)
          : identifier == ID3TagFilters.folderView
          ? _handleFolderFilter(context, vm)
          : identifier == ID3TagFilters.unassigned
          ? vm.updateFilter(identifier, !vm.tagFilter.unassigned)
          : _handleFilter(identifier, context, vm),
      onCleared: () => vm.clear(identifier),
    );
  }

  /// Returns the chosen value of the active filter [identifier]: the date
  /// range or the number of chosen values.
  String? _value(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String identifier,
  ) {
    var tagFilter = vm.tagFilter;
    if (identifier == ID3TagFilters.date) {
      var format = DateFormat.yMd(AppLocalizations.of(context)!.localeName);
      var start = tagFilter.startDate;
      var end = tagFilter.endDate;
      if (start == null || end == null) {
        return null;
      }

      return start == end
          ? format.format(start)
          : '${format.format(start)} – ${format.format(end)}';
    }

    var values = tagFilter[identifier];
    return values is List && values.isNotEmpty ? '${values.length}' : null;
  }

  /// Updates the folder view tag.
  Future _handleFolderFilter(
    BuildContext context,
    RecordTagFilterViewModel vm,
  ) async {
    var isFolderView = !(filter as ID3TagFilter).isGrouped;
    await vm.updateFilter(ID3TagFilters.folderView, isFolderView);
  }

  /// Shows a date range dialog to handle the date filter.
  Future _handleDateFilter(
    BuildContext context,
    RecordTagFilterViewModel vm,
  ) async {
    var tagFilter = vm.tagFilter;
    var dates = await showDateRangeDialog(
      context,
      initial: tagFilter.startDate != null && tagFilter.endDate != null
          ? DateTimeRange(start: tagFilter.startDate!, end: tagFilter.endDate!)
          : null,
    );
    if (dates == null) {
      return;
    }

    vm.updateFilter(ID3TagFilters.date, dates);
  }

  /// Creates an [AsyncSelectListDialog] to handle list filters.
  Future _handleFilter(
    String identifier,
    BuildContext context,
    RecordTagFilterViewModel vm,
  ) async {
    var selectedValues = await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AsyncSelectListDialog(
          loadData: ({filter, offset, take}) => vm.load(
            identifier,
            AppLocalizations.of(context)!,
            filter: filter,
            offset: offset,
            take: take,
          ),
          initialSelected: vm.tagFilter[identifier],
          initialExcluded: vm.tagFilter.isInverted(identifier),
        );
      },
    );
    if (selectedValues == null) {
      return;
    }

    final (values, excluded) = selectedValues as (List<dynamic>, bool);
    vm.updateFilter(identifier, values, inverted: excluded);
  }
}
