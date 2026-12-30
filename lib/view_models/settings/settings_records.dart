import 'package:flutter/foundation.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/types/records/record_grouping.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the settings of the records list, which the app stores.
class SettingsRecordsViewModel extends ChangeNotifier with DisposableNotifier {
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// Grouping of the records list.
  RecordGrouping grouping = RecordGrouping.dateAndAlbum;

  /// Whether the headers of the date and album groups show the album first.
  bool groupAlbumFirst = false;

  /// Loads the settings.
  Future<void> load() async {
    grouping = RecordGrouping.parse(
      await _storage.get(StorageKey.recordGrouping),
    );
    groupAlbumFirst = await _storage.getFlag(StorageKey.groupAlbumFirst);
  }

  /// Stores the [value] as grouping of the records list.
  Future<void> setGrouping(RecordGrouping value) async {
    grouping = value;
    await _storage.set(StorageKey.recordGrouping, value.name);
    notifyListeners();
  }

  /// Stores whether the headers of the date and album groups show the album
  /// first.
  Future<void> setGroupAlbumFirst(bool value) async {
    groupAlbumFirst = value;
    await _storage.setFlag(StorageKey.groupAlbumFirst, value);
    notifyListeners();
  }
}
