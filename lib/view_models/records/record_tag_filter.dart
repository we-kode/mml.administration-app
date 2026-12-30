import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_state_option.dart';
import 'package:mml_admin/models/federation/record_sync_state.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';
import 'package:mml_admin/models/federation/sync_state_option.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/common/secure_storage.dart';

/// View model for the records tag filter.
class RecordTagFilterViewModel extends ChangeNotifier {
  /// The active [ID3TagFilter].
  final ID3TagFilter tagFilter;

  /// [RecordService] used to load data for the tag filter.
  final RecordService _service = RecordService.getInstance();

  /// [SecureStorageService] used to load and save settings.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  final BackupService _backup = BackupService.getInstance();

  /// Whether records are backed up, so the filter of their state is shown.
  bool get hasBackup => _backup.status.value?.isSetUp ?? false;

  /// Initializes the view model.
  RecordTagFilterViewModel(this.tagFilter) {
    tagFilter.addListener(notifyListeners);
    _backup.status.addListener(notifyListeners);
  }

  @override
  void dispose() {
    tagFilter.removeListener(notifyListeners);
    _backup.status.removeListener(notifyListeners);
    super.dispose();
  }

  /// Clears the filter value of the [identifier].
  void clear(String identifier) async {
    tagFilter.clear(identifier);
    if (identifier == ID3TagFilters.folderView) {
      await _storage.setFlag(StorageKey.folderView, false);
    }
    notifyListeners();
  }

  /// Clears all filters, which narrow the shown records.
  void clearFilters() {
    tagFilter.clearFilters();
    notifyListeners();
  }

  /// Updates the tag filter [identifier] with the [selectedValues]. Records
  /// matching none of the values are loaded, if [inverted] is set.
  Future updateFilter(
    String identifier,
    dynamic selectedValues, {
    bool inverted = false,
  }) async {
    tagFilter.setInverted(identifier, inverted);
    tagFilter[identifier] = selectedValues;
    if (identifier == ID3TagFilters.folderView) {
      await _storage.setFlag(StorageKey.folderView, selectedValues as bool);
    }
    notifyListeners();
  }

  /// Loads data by [identifier] function. The [locales] are used for the
  /// names of the synchronization states.
  Future<ModelList> load(
    String identifier,
    AppLocalizations locales, {
    String? filter,
    int? offset,
    int? take,
  }) async {
    switch (identifier) {
      case ID3TagFilters.artists:
        return _service.getArtists(filter, offset, take);
      case ID3TagFilters.genres:
        return _service.getGenres(filter, offset, take);
      case ID3TagFilters.albums:
        return _service.getAlbums(filter, offset, take);
      case ID3TagFilters.languages:
        return _service.getLanguages(filter, offset, take);
      case ID3TagFilters.groups:
        return GroupService.getInstance().getGroups(filter, offset, take);
      case ID3TagFilters.instances:
        return FederationService.getInstance().getInstances(filter);
      case ID3TagFilters.syncStates:
        var states = RecordSyncState.all
            .map((state) => SyncStateOption(state, locales))
            .toList();
        return ModelList(states, 0, states.length);
      case ID3TagFilters.backupStates:
        var states = RecordBackupState.options
            .map((state) => BackupStateOption(state, locales))
            .toList();
        return ModelList(states, 0, states.length);
    }

    throw UnimplementedError();
  }
}
