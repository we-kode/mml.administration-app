import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/player/record_cover_player.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/models/id3_tag_filter.dart';
import 'package:mml_admin/models/federation/record_sync_state.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/models/record_language.dart';
import 'package:mml_admin/models/record_folder.dart';
import 'package:mml_admin/types/record_grouping.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/views/records/edit.dart';
import 'package:mml_admin/views/records/record_tag_filter.dart';
import 'package:mml_admin/components/common/expandable_fab.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/upload.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/upload.dart';
import 'package:mml_admin/services/upload_formats.dart';
import 'package:mml_admin/view_models/main.dart';
import 'package:mml_admin/views/upload/tagging.dart';
import 'package:mml_admin/components/upload/upload_drop_target.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Overview screen of the uploaded records to the music lib.
class RecordsScreen extends StatelessWidget {
  /// Initializes the instance.
  const RecordsScreen({super.key});

  /// Builds the records overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordsViewModel>(
      create: (context) => RecordsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RecordsViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncContent<bool>(
          load: () => vm.init(context),
          builder: (context, result) {
            return UploadDropTarget(
              enabled: vm.canUpload,
              onDrop: RecordUploadDialog.showDropped,
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  vm.grouping,
                  UploadFormatsService.getInstance().supportsTagging,
                ]),
                builder: (context, _) {
                  final grouping = vm.grouping.value;
                  return AsyncListView(
                    refresh: Listenable.merge([
                      UploadService.getInstance().uploaded,
                      vm.grouping,
                    ]),
                    showAddButton: vm.canUpload,
                    avatarOverlay: (item) =>
                        item is Record && item.recordId != null
                        ? RecordCoverPlayer(recordId: item.recordId!)
                        : const SizedBox.shrink(),
                    subfilter: RecordTagFilter(
                      isFolderView: vm.isFolderView,
                      isSyncSupported: vm.isSyncSupported,
                    ),
                    grouping: grouping,
                    groupFilterOf: (item) =>
                        item is Record ? item.getGroupFilterOf(grouping) : null,
                    groupLinesOf: grouping == RecordGrouping.dateAndAlbum
                        ? (item, group) => item is Record
                              ? item.getDateAndAlbumLines(
                                  group,
                                  albumFirst: vm.groupAlbumFirst,
                                )
                              : (group, null)
                        : null,
                    groupOf: switch (grouping) {
                      RecordGrouping.dateAndAlbum => null,
                      RecordGrouping.date =>
                        (item) => item is Record ? item.getDateGroup() : null,
                      RecordGrouping.month =>
                        (item) => item is Record ? item.getMonthGroup() : null,
                      RecordGrouping.year =>
                        (item) => item is Record ? item.getYearGroup() : null,
                      RecordGrouping.language => (item) => _name(
                        item is Record
                            ? RecordLanguage.namesOf(
                                item.language,
                                locales.localeName,
                              )
                            : null,
                        locales.withoutLanguage,
                      ),
                      RecordGrouping.album => (item) => _name(
                        item is Record ? item.album : null,
                        locales.withoutAlbum,
                      ),
                      RecordGrouping.artist => (item) => _name(
                        item is Record ? item.artist : null,
                        locales.withoutArtist,
                      ),
                      RecordGrouping.genre => (item) => _name(
                        item is Record ? item.genre : null,
                        locales.withoutGenre,
                      ),
                      RecordGrouping.none => (item) => null,
                    },
                    navState: vm.navigationState,
                    moveUp: (subFilter) {
                      vm.moveFolderUp(subFilter as ID3TagFilter);
                      vm.navigationState.path = RecordFolder.fromDate(
                        subFilter.startDate,
                        subFilter.endDate,
                      )?.getIdentifier();
                    },
                    addLabel: locales.uploadStart,
                    subactions: [
                      ActionButton(
                        icon: const Icon(Symbols.file_upload),
                        label: locales.uploadFiles,
                        onPressed: () => RecordUploadDialog.pickAndShow(
                          RecordsViewModel.pickFiles(locales),
                        ),
                      ),
                      ActionButton(
                        icon: const Icon(Symbols.drive_folder_upload),
                        label: locales.uploadFolder,
                        onPressed: () => RecordUploadDialog.pickAndShow(
                          RecordsViewModel.pickFolder(locales),
                        ),
                      ),
                      if (UploadFormatsService.getInstance()
                          .supportsTagging
                          .value)
                        ActionButton(
                          icon: const Icon(Symbols.sell),
                          label: locales.tagUpload,
                          onPressed: () async {
                            await TaggingScreen.open(
                              Provider.of<MainViewModel>(
                                context,
                                listen: false,
                              ),
                            );
                            return false;
                          },
                        ),
                    ],
                    deleteItems: vm.canDelete
                        ? <T>(List<T> items) => vm.delete(items, context)
                        : null,
                    editItem: (ModelBase item, Subfilter? subfilter) async {
                      if (item is RecordFolder) {
                        vm.navigationState.path = item.getIdentifier();
                        (subfilter as ID3TagFilter)[ID3TagFilters.date] =
                            DateTimeRange(
                              start: DateTime(
                                item.year,
                                item.month ?? 1,
                                item.day ?? 1,
                              ),
                              end: DateTime(
                                item.year,
                                item.month ?? 12,
                                item.day ??
                                    DateUtils.getDaysInMonth(
                                      item.year,
                                      item.month ?? 12,
                                    ),
                              ),
                            );
                        return true;
                      }

                      if (!vm.canEdit) {
                        return false;
                      }

                      return await showSideSheet(
                        context: context,
                        reopen: true,
                        builder: (BuildContext context) {
                          return RecordEditDialog(
                            recordId: (item as Record).recordId,
                          );
                        },
                      );
                    },
                    loadData:
                        ({
                          String? filter,
                          int? offset,
                          int? take,
                          dynamic subfilter,
                        }) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!(subfilter as ID3TagFilter).isGrouped) {
                              vm.navigationState.path = null;
                            }
                          });

                          return vm.load(
                            filter: filter,
                            offset: offset,
                            take: take,
                            subfilter: subfilter,
                          );
                        },
                    availableTags: vm.groups,
                    onChangedAvailableTags: (item, changedTags) =>
                        vm.groupsChanged(item, changedTags),
                    itemActions: [
                      if (vm.canAssignGroups)
                        ItemAction(
                          icon: Symbols.assignment_add,
                          label: locales.assignTo,
                          run: <T>(List<T> items) async {
                            var selectedGroups =
                                await AsyncSelectListDialog.assign(
                                  context,
                                  title: locales.permissionAssignGroups,
                                  loadData: ({filter, offset, take}) =>
                                      vm.loadGroups(),
                                  loadInitial: () =>
                                      vm.loadAssignedGroups(items),
                                );
                            if (selectedGroups == null) {
                              return false;
                            }

                            await withProgress(
                              () => vm.assignGroups(
                                items,
                                selectedGroups.$1,
                                selectedGroups.$2,
                              ),
                            );
                            return true;
                          },
                        ),
                      if (vm.isShareSupported && vm.canShare)
                        ItemAction(
                          icon: Symbols.share,
                          label: locales.share,
                          run: <T>(List<T> items) => vm.share(items, context),
                        ),
                      if (vm.isSyncSupported && vm.canSync) ...[
                        ItemAction(
                          icon: Symbols.sync,
                          label: locales.synchronize,
                          run: <T>(List<T> items) =>
                              vm.synchronize(items, context),
                        ),
                        ItemAction(
                          icon: Symbols.sync_disabled,
                          label: locales.revokeSync,
                          offeredFor: (item) =>
                              item is! Record ||
                              item.syncState != RecordSyncState.none,
                          run: <T>(List<T> items) =>
                              vm.revokeSync(items, context),
                        ),
                      ],
                      if (vm.canBackup)
                        ItemAction(
                          icon: Symbols.backup,
                          label: locales.backupUpload,
                          offeredFor: (item) => item is Record,
                          run: <T>(List<T> items) => vm.backUp(items, context),
                        ),
                      if ((AiService.getInstance().status.value?.enabled ??
                              false) &&
                          vm.canReprocess)
                        ItemAction(
                          icon: Symbols.lyrics,
                          label: locales.transcribe,
                          run: <T>(List<T> items) =>
                              vm.transcribe(items, context),
                        ),
                      if (vm.canLock)
                        ItemAction(
                          icon: Symbols.lock_outline,
                          label: locales.lock,
                          run: <T>(List<T> items) async {
                            await withProgress(() => vm.lockRecords(items));
                            return true;
                          },
                        ),
                    ],
                    enableFastActionSwitch: vm.canAssignGroups,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  /// Returns the [name] of a group or [fallback], if it has none.
  static String _name(String? name, String fallback) =>
      name?.trim().isNotEmpty ?? false ? name! : fallback;
}
