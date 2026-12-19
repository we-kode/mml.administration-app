import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/async_list_view.dart';
import 'package:mml_admin/components/async_select_list_dialog.dart';
import 'package:mml_admin/models/id3_tag_filter.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/models/record_folder.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/views/records/edit.dart';
import 'package:mml_admin/views/records/record_tag_filter.dart';
import 'package:mml_admin/components/expandable_fab.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/upload.dart';
import 'package:mml_admin/services/ai.dart';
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

        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return AsyncListView(
              showAddButton: vm.canUpload,
              subfilter: RecordTagFilter(
                isFolderView: vm.isFolderView,
                isSyncSupported: vm.isSyncSupported,
              ),
              navState: vm.navigationState,
              moveUp: (subFilter) {
                vm.moveFolderUp(subFilter as ID3TagFilter);
                vm.navigationState.path = RecordFolder.fromDate(
                  subFilter.startDate,
                  subFilter.endDate,
                )?.getIdentifier();
              },
              subactions: [
                ActionButton(
                  icon: const Icon(Symbols.drive_folder_upload),
                  onPressed: () async {
                    String? selected = await RecordsViewModel.pick(
                      () => getDirectoryPath(
                        confirmButtonText: locales.uploadFolder,
                      ),
                    );
                    if (selected == null) {
                      return false;
                    }

                    await RecordUploadDialog.show(
                      folderPath: selected,
                      files: const [],
                    );
                    return true;
                  },
                ),
                ActionButton(
                  icon: const Icon(Symbols.file_upload),
                  onPressed: () async {
                    List<XFile>? selected = await RecordsViewModel.pick(
                      () => openFiles(
                        acceptedTypeGroups: const [
                          XTypeGroup(
                            label: 'MP3',
                            extensions: ['mp3'],
                            uniformTypeIdentifiers: ['public.mp3'],
                            mimeTypes: ['audio/mpeg'],
                          ),
                        ],
                        confirmButtonText: locales.uploadFiles,
                      ),
                    );
                    if (selected == null || selected.isEmpty) {
                      return false;
                    }

                    await RecordUploadDialog.show(
                      folderPath: null,
                      files: selected.map((file) => file.path).toList(),
                    );
                    return true;
                  },
                ),
              ],
              deleteItems: vm.canDelete
                  ? <T>(List<T> items) => vm.delete(items, context)
                  : null,
              editItem: (ModelBase item, Subfilter? subfilter) async {
                if (item is RecordFolder) {
                  vm.navigationState.path = item.getIdentifier();
                  (subfilter
                      as ID3TagFilter)[ID3TagFilters.date] = DateTimeRange(
                    start: DateTime(item.year, item.month ?? 1, item.day ?? 1),
                    end: DateTime(
                      item.year,
                      item.month ?? 12,
                      item.day ??
                          DateUtils.getDaysInMonth(item.year, item.month ?? 12),
                    ),
                  );
                  return true;
                }

                if (!vm.canEdit) {
                  return false;
                }

                return await showDialog(
                  barrierDismissible: false,
                  context: context,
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
              assignItems: !vm.canAssignGroups
                  ? null
                  : <T>(List<T> items) async {
                      var selectedGroups = await showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return AsyncSelectListDialog(
                            loadData: ({filter, offset, take}) =>
                                vm.loadGroups(),
                            initialSelected: const [],
                            threeState: true,
                            loadInitial: () => vm.loadAssignedGroups(items),
                          );
                        },
                      );
                      if (selectedGroups == null) {
                        return false;
                      }

                      await vm.assignGroups(
                        items,
                        List<String>.from(selectedGroups[0]),
                        List<String>.from(selectedGroups[1]),
                      );
                      return true;
                    },
              shareItems: vm.isShareSupported && vm.canShare
                  ? <T>(List<T> items) => vm.share(items, context)
                  : null,
              syncItems: vm.isSyncSupported && vm.canSync
                  ? <T>(List<T> items) => vm.synchronize(items, context)
                  : null,
              revokeSyncItems: vm.isSyncSupported && vm.canSync
                  ? <T>(List<T> items) => vm.revokeSync(items, context)
                  : null,
              transcribeItems:
                  (AiService.getInstance().status.value?.enabled ?? false) &&
                      vm.canReprocess
                  ? <T>(List<T> items) => vm.transcribe(items, context)
                  : null,
              lockItems: !vm.canLock
                  ? null
                  : <T>(List<T> items) async {
                      await vm.lockRecords(items);
                      return true;
                    },
              enableFastActionSwitch: vm.canAssignGroups,
            );
          },
        );
      },
    );
  }
}
