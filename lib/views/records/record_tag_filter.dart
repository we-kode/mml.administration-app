import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/tag_filter_chip.dart';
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
              TagFilterChip(
                viewModel: vm,
                identifier: ID3TagFilters.folderView,
                label: locales.folder,
                icon: Symbols.folder,
              ),
              if (!(filter as ID3TagFilter).isGrouped)
                _dateTag(context, vm, locales.date, Symbols.calendar_month),
              _tag(
                vm,
                ID3TagFilters.artists,
                locales.artist,
                Symbols.person,
                locales,
              ),
              _tag(
                vm,
                ID3TagFilters.genres,
                locales.genre,
                Symbols.genres,
                locales,
              ),
              _tag(
                vm,
                ID3TagFilters.albums,
                locales.album,
                Symbols.library_music,
                locales,
              ),
              _tag(
                vm,
                ID3TagFilters.languages,
                locales.language,
                Symbols.translate,
                locales,
              ),
              _tag(
                vm,
                ID3TagFilters.groups,
                locales.groups,
                Symbols.vibration,
                locales,
              ),
              if (isSyncSupported) ...[
                TagFilterChip(
                  viewModel: vm,
                  identifier: ID3TagFilters.unassigned,
                  label: locales.unassigned,
                  icon: Symbols.label_off,
                ),
                _tag(
                  vm,
                  ID3TagFilters.instances,
                  locales.recordsOfInstance,
                  Symbols.hub,
                  locales,
                ),
                _tag(
                  vm,
                  ID3TagFilters.syncStates,
                  locales.syncState,
                  Symbols.sync,
                  locales,
                ),
              ],
              if (vm.hasBackup)
                _tag(
                  vm,
                  ID3TagFilters.backupStates,
                  locales.backup,
                  Symbols.backup,
                  locales,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Creates the tag of the filter [identifier], whose values are chosen from
  /// a list.
  Widget _tag(
    RecordTagFilterViewModel vm,
    String identifier,
    String label,
    IconData icon,
    AppLocalizations locales,
  ) => TagFilterChip(
    viewModel: vm,
    identifier: identifier,
    label: label,
    icon: icon,
    load: ({filter, offset, take}) => vm.load(
      identifier,
      locales,
      filter: filter,
      offset: offset,
      take: take,
    ),
  );

  /// Creates the tag of the date range.
  Widget _dateTag(
    BuildContext context,
    RecordTagFilterViewModel vm,
    String label,
    IconData icon,
  ) {
    final range = vm.tagFilter[ID3TagFilters.date] as DateTimeRange?;
    final format = DateFormat.yMd(AppLocalizations.of(context)!.localeName);
    return TagFilterChip(
      viewModel: vm,
      identifier: ID3TagFilters.date,
      label: label,
      icon: icon,
      value: range == null
          ? null
          : range.start == range.end
          ? format.format(range.start)
          : '${format.format(range.start)} – ${format.format(range.end)}',
      onPressed: () async {
        final dates = await showDateRangeDialog(context, initial: range);
        if (dates != null) {
          await vm.updateFilter(ID3TagFilters.date, dates);
        }
      },
    );
  }
}
