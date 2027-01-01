import 'package:material_ui/material_ui.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/common/tag_filter.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';

part 'id3_tag_filter.g.dart';

/// ID§ tag filters for records.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ID3TagFilter extends TagFilter {
  /// Ids opf artist tags.
  List<String> artists = [];

  /// Ids of genre tags.
  List<String> genres = [];

  /// Ids of album tags.
  List<String> albums = [];

  /// Ids of language tags.
  List<String> languages = [];

  /// Ids of groups tags.
  List<String> groups = [];

  /// Only records without any group are loaded if set.
  bool unassigned = false;

  /// Names of the instances owning the records.
  List<String> instances = [];

  /// Synchronization states of the records, see [RecordSyncState].
  List<int> syncStates = [];

  /// Backup states of the records, see [RecordBackupState].
  List<int> backupStates = [];

  /// Start date of a date interval or null if not set.
  DateTime? startDate;

  /// End date of a date interval or null if not set.
  DateTime? endDate;

  /// Initializes the model.
  ID3TagFilter({
    List<String>? artists,
    List<String>? genres,
    List<String>? albums,
    List<String>? languages,
    List<String>? groups,
    List<String>? instances,
    List<int>? syncStates,
    List<int>? backupStates,
    this.unassigned = false,
    this.startDate,
    this.endDate,
    isFolderView = false,
  }) {
    this.artists = artists ?? [];
    this.genres = genres ?? [];
    this.albums = albums ?? [];
    this.languages = languages ?? [];
    this.groups = groups ?? [];
    this.instances = instances ?? [];
    this.syncStates = syncStates ?? [];
    this.backupStates = backupStates ?? [];
    isGrouped = isFolderView;
  }

  /// Converts a json object/map to the model.
  factory ID3TagFilter.fromJson(Map<String, dynamic> json) =>
      _$ID3TagFilterFromJson(json);

  /// Converts the current model to a json object/map.
  Map<String, dynamic> toJson() => _$ID3TagFilterToJson(this);

  @override
  void setValue(String identifier, dynamic value) {
    switch (identifier) {
      case ID3TagFilters.artists:
        artists = value as List<String>;
      case ID3TagFilters.genres:
        genres = value as List<String>;
      case ID3TagFilters.albums:
        albums = value as List<String>;
      case ID3TagFilters.languages:
        languages = value as List<String>;
      case ID3TagFilters.groups:
        groups = value as List<String>;
      case ID3TagFilters.unassigned:
        unassigned = value as bool;
      case ID3TagFilters.instances:
        instances = value as List<String>;
      case ID3TagFilters.syncStates:
        syncStates = List<int>.from(value as List);
      case ID3TagFilters.backupStates:
        backupStates = List<int>.from(value as List);
      case ID3TagFilters.date:
        var range = value as DateTimeRange?;
        startDate = range?.start;
        endDate = range?.end;
      case ID3TagFilters.folderView:
        startDate = null;
        endDate = null;
        isGrouped = value as bool;
    }
  }

  @override
  dynamic operator [](String identifier) => switch (identifier) {
    ID3TagFilters.artists => artists,
    ID3TagFilters.genres => genres,
    ID3TagFilters.albums => albums,
    ID3TagFilters.languages => languages,
    ID3TagFilters.groups => groups,
    ID3TagFilters.unassigned => unassigned,
    ID3TagFilters.instances => instances,
    ID3TagFilters.syncStates => syncStates,
    ID3TagFilters.backupStates => backupStates,
    ID3TagFilters.date =>
      startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
    ID3TagFilters.folderView => isGrouped,
    _ => null,
  };

  /// Replaces the tag filters and the date interval with the values of the
  /// [other] filter. Listeners are notified once.
  @override
  void replaceWith(ID3TagFilter other) {
    artists = other.artists;
    genres = other.genres;
    albums = other.albums;
    languages = other.languages;
    groups = other.groups;
    unassigned = other.unassigned;
    instances = other.instances;
    syncStates = other.syncStates;
    backupStates = other.backupStates;
    startDate = other.startDate;
    endDate = other.endDate;
    inverted = [...other.inverted];
    notifyListeners();
  }

  @override
  bool isInvertible(String identifier) =>
      ID3TagFilters.invertible.contains(identifier);

  @override
  bool isNotEmpty(String identifier) => identifier == ID3TagFilters.date
      ? startDate != null
      : super.isNotEmpty(identifier);

  // The date narrows the records, unless it is the shown folder.
  @override
  List<String> get valueFilters => [
    ...ID3TagFilters.invertible,
    ID3TagFilters.unassigned,
    if (!isGrouped) ID3TagFilters.date,
  ];
}

/// Holds the tags identifiers on which records can be fitlered.
abstract class ID3TagFilters {
  /// Artists tag identifier.
  static const String artists = "artists";

  /// Albums tag identifier.
  static const String albums = "albums";

  /// Date tag identifier.
  static const String date = "date";

  /// Genres tag identifier.
  static const String genres = "genres";

  /// Folder view identifier.
  static const String folderView = "folderView";

  /// Languages tag identifier.
  static const String languages = "languages";

  /// Group tag identifier.
  static const String groups = "groups";

  /// Identifier of the filter for records without groups.
  static const String unassigned = "unassigned";

  /// Owner instances identifier.
  static const String instances = "instances";

  /// Synchronization states identifier.
  static const String syncStates = "syncStates";

  /// Backup states identifier.
  static const String backupStates = "backupStates";

  /// Identifiers of the tags, whose selected values can be excluded.
  static const List<String> invertible = [
    artists,
    genres,
    albums,
    languages,
    groups,
    instances,
    syncStates,
    backupStates,
  ];
}
