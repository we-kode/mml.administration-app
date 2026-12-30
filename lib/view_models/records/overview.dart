import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/navigation_state.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/models/records/record_folder.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/services/share/share.dart';
import 'package:mml_admin/services/federation/sync.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/types/records/record_grouping.dart';
import 'package:mml_admin/view_models/records/share.dart';
import 'package:mml_admin/view_models/federation/overview.dart';

/// View model for the records overview screen.
class RecordsViewModel extends ChangeNotifier {
  /// Route for the records overview screen.
  static String route = '/records';

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether records can be uploaded.
  bool get canUpload => _permissions.can([Permissions.recordsUpload]);

  /// Whether records can be opened.
  bool get canEdit => _permissions.can([
    Permissions.recordsEdit,
    Permissions.recordsAssignGroups,
    Permissions.recordsLock,
    Permissions.transcriptsView,
  ]);

  /// Whether records can be deleted.
  bool get canDelete => _permissions.can([Permissions.recordsDelete]);

  /// Whether groups can be assigned.
  bool get canAssignGroups =>
      _permissions.can([Permissions.recordsAssignGroups]);

  /// Whether records can be locked.
  bool get canLock => _permissions.can([Permissions.recordsLock]);

  /// Whether records can be synchronized.
  bool get canSync => _permissions.can([Permissions.recordsSync]);

  /// Whether records can be backed up.
  bool get canBackup =>
      (BackupService.getInstance().status.value?.isSetUp ?? false) &&
      _permissions.can([Permissions.recordsBackup]);

  /// Whether records can be shared.
  bool get canShare => _permissions.can([Permissions.shareCreate]);

  /// Whether the AI can transcribe records again.
  bool get canTranscribe =>
      (AiService.getInstance().status.value?.enabled ?? false) &&
      _permissions.can([Permissions.aiJobsReprocess]);

  /// Whether the server supports the tagging of raw files.
  ValueListenable<bool> get supportsTagging =>
      UploadFormatsService.getInstance().supportsTagging;

  /// Notifies, when the records have to be loaded again.
  late final Listenable reloads = Listenable.merge([
    UploadService.getInstance().uploaded,
    grouping,
  ]);

  /// [RecordService] used to load data for the records uplaod dialog.
  final RecordService _service = RecordService.getInstance();

  /// Indicates if the folder view is active or not.
  bool isFolderView = false;

  /// Grouping of the list, which the admin chooses in the settings.
  final ValueNotifier<RecordGrouping> grouping = ValueNotifier(
    RecordGrouping.dateAndAlbum,
  );

  /// Whether the headers of the date and album groups show the album first.
  bool groupAlbumFirst = false;

  /// The navigation state of the actual view.
  final navigationState = NavigationState();

  /// [GroupService] used to load data for the groups of the client editing
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Available groups.
  late ModelList groups;

  /// Whether the server supports the synchronization.
  bool isSyncSupported = true;

  /// Whether the server supports share links.
  bool isShareSupported = true;

  /// Whether a file or folder picker is being opened or is open.
  static final ValueNotifier<bool> isPicking = ValueNotifier(false);

  /// Opens the file or folder picker [open] and returns its result. The app
  /// shows the busy cursor until the picker is closed.
  ///
  /// Returns null without opening a picker while another picker is open.
  static Future<T?> pick<T>(Future<T?> Function() open) async {
    if (isPicking.value) {
      return null;
    }

    isPicking.value = true;
    try {
      await WidgetsBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 100),
        onTimeout: () {},
      );
      return await open();
    } finally {
      isPicking.value = false;
    }
  }

  /// Lets the admin pick a folder to upload. Returns its path or an empty
  /// list, if no folder was picked.
  static Future<List<String>> pickFolder(AppLocalizations locales) async {
    var folder = await pick(
      () => getDirectoryPath(confirmButtonText: locales.uploadFolder),
    );
    return [?folder];
  }

  /// Lets the admin pick audio files to upload. Returns their paths.
  static Future<List<String>> pickFiles(AppLocalizations locales) async {
    var files = await pick(
      () => openFiles(
        acceptedTypeGroups: [
          XTypeGroup(
            label: 'Audio',
            extensions: UploadFormatsService.getInstance().extensions.value,
            uniformTypeIdentifiers: const ['public.audio'],
          ),
        ],
        confirmButtonText: locales.uploadFiles,
      ),
    );
    return [for (var file in files ?? <XFile>[]) file.path];
  }

  /// Initializes the view model.
  Future<bool> init(BuildContext context) {
    return Future.microtask(() async {
      final storage = SecureStorageService.getInstance();
      isFolderView = await storage.getFlag(StorageKey.folderView);
      grouping.value = RecordGrouping.parse(
        await storage.get(StorageKey.recordGrouping),
      );
      groupAlbumFirst = await storage.getFlag(StorageKey.groupAlbumFirst);
      groups = await _groupService.getMediaGroups(null, 0, -1);
      isSyncSupported = await SyncService.getInstance().get() != null;
      isShareSupported = await ShareService.getInstance().isSupported();
      return true;
    });
  }

  /// Loads the records with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    Subfilter? subfilter,
  }) async {
    if (subfilter is ID3TagFilter &&
        subfilter.isGrouped &&
        (subfilter.startDate == null ||
            subfilter.startDate != subfilter.endDate)) {
      return _service.getRecordsFolder(filter, offset, take, subfilter);
    }

    return _service.getRecords(
      filter,
      offset,
      take,
      subfilter as ID3TagFilter?,
      sort: grouping.value.sort,
    );
  }

  /// Deletes the records with the passed [recordIds] or or aborts, if the user
  /// cancels the operation.
  Future<bool> delete<T>(List<T> items, BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var hasBackup = BackupService.getInstance().status.value?.isSetUp ?? false;
    var shouldDelete = await showDeleteDialog(
      context,
      message: hasBackup
          ? '${locales.deleteConfirmation}\n\n${locales.backupDeleteInfo}'
          : null,
    );

    if (shouldDelete && items.isNotEmpty) {
      try {
        await withProgress(
          () => items.first is Record
              ? _service.delete(
                  items
                      .map<String>((T e) => (e as Record).getIdentifier())
                      .toList(),
                )
              : _service.deleteFolder(
                  items
                      .map<RecordFolder>((T e) => (e as RecordFolder))
                      .toList(),
                ),
        );
      } catch (e) {
        // Do not reload list on error!
        return false;
      }
    }

    return shouldDelete;
  }

  /// Loads the next folder which is before actual date range filtered by [subFilter].
  void moveFolderUp(ID3TagFilter subFilter) {
    if (subFilter.startDate == null) {
      return;
    }
    if (subFilter.startDate == subFilter.endDate) {
      subFilter[ID3TagFilters.date] = DateTimeRange(
        start: DateTime(
          subFilter.startDate!.year,
          subFilter.startDate!.month,
          1,
        ),
        end: DateTime(
          subFilter.endDate!.year,
          subFilter.endDate!.month,
          DateUtils.getDaysInMonth(
            subFilter.endDate!.year,
            subFilter.endDate!.month,
          ),
        ),
      );
    } else if (subFilter.startDate!.month == subFilter.endDate!.month) {
      subFilter[ID3TagFilters.date] = DateTimeRange(
        start: DateTime(subFilter.startDate!.year, 1, 1),
        end: DateTime(subFilter.endDate!.year, 12, 31),
      );
    } else {
      subFilter.clear(ID3TagFilters.date);
    }
  }

  /// Updates the groups of the [item].
  Future<void> groupsChanged(
    ModelBase item,
    List<ModelBase> changedGroups,
  ) async {
    (item as Record).groups = changedGroups.map((e) => e as Group).toList();
    await _service.updateRecord(item);
  }

  /// Assigns groups to records.
  Future assignGroups<T>(
    List<T> items,
    List<String> initialGroups,
    List<String> selectedGroups,
  ) async {
    var isRecords = items.any((element) => element is Record);
    if (isRecords) {
      await _service.assign(
        items.map((e) => (e as Record).recordId!).toList(),
        initialGroups,
        selectedGroups,
      );
      return;
    }

    await _service.assignFolders(
      items.map((e) => (e as RecordFolder)).toList(),
      initialGroups,
      selectedGroups,
    );
  }

  /// Load available groups.
  Future<ModelList> loadGroups() async {
    return groups;
  }

  /// Changes the lock state of selected [items].
  Future lockRecords(List items) async {
    var isRecords = items.any((element) => element is Record);
    if (isRecords) {
      await _service.lock(items.map((e) => (e as Record).recordId!).toList());
      return;
    }

    await _service.lockFolders(items.map((e) => (e as RecordFolder)).toList());
  }

  /// Synchronizes the selected [items] with the partner instances the admin
  /// selects and shows the result. Returns false, so the selection stays
  /// active.
  Future<bool> synchronize(List items, BuildContext context) async {
    await synchronizeRecords(
      context,
      recordIds: items.whereType<Record>().map((e) => e.recordId!).toList(),
      folders: items.whereType<RecordFolder>().toList(),
    );
    return false;
  }

  /// Backs the selected records up, which have no backup yet. Returns whether
  /// it was requested, so the selection ends.
  Future<bool> backUp(List items, BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var ids = items.whereType<Record>().map((e) => e.recordId!).toList();
    if (ids.isEmpty) {
      return false;
    }

    try {
      await withProgress(() => BackupService.getInstance().create(ids));
      MessengerService.getInstance().showMessage(
        locales.backupSelected(ids.length),
      );
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  /// Transcribes and prepares the selected records again after the admin
  /// confirmed it. Transcripts changed by an admin are kept. Returns whether
  /// the records were scheduled, so the selection ends.
  Future<bool> transcribe(List items, BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var ids = items.whereType<Record>().map((e) => e.recordId!).toList();
    if (ids.isEmpty ||
        !await showConfirmDialog(
          context,
          title: locales.transcribe,
          message: locales.transcribeQuestion(ids.length),
          action: locales.transcribe,
        )) {
      return false;
    }

    try {
      await withProgress(() => AiService.getInstance().reprocess(ids));
      MessengerService.getInstance().showMessage(
        locales.transcribeStarted(ids.length),
      );
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  /// Creates a share link for the selected [items] and shows it. Returns false,
  /// so the selection stays active.
  Future<bool> share(List items, BuildContext context) async {
    await shareRecords(
      context,
      recordIds: items.whereType<Record>().map((e) => e.recordId!).toList(),
      folders: items.whereType<RecordFolder>().toList(),
    );
    return false;
  }

  /// Revokes the synchronization of the selected [items] with the partner
  /// instances the admin selects and shows the result. Returns true, so the
  /// list is reloaded.
  Future<bool> revokeSync(List items, BuildContext context) async {
    await revokeRecords(
      context,
      recordIds: items.whereType<Record>().map((e) => e.recordId!).toList(),
      folders: items.whereType<RecordFolder>().toList(),
    );
    return true;
  }

  /// Loads the assigned groups.
  Future<List<String>> loadAssignedGroups(List items) async {
    var isRecords = items.any((element) => element is Record);
    var groups = List.empty(growable: true);
    if (isRecords) {
      groups = await _service.assignedGroups(
        items.map((e) => (e as Record).recordId!).toList(),
      );
    } else {
      groups = await _service.assignedFolderGroups(
        items.map((e) => (e as RecordFolder)).toList(),
      );
    }

    return groups.map((e) => (e as Group).id!).toList();
  }
}
