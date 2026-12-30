import 'package:material_ui/material_ui.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';

part 'id3_tag_filter.g.dart';

/// ID§ tag filters for records.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ID3TagFilter extends Subfilter {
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

  /// Identifiers of the filters, which return the entries matching none of
  /// their selected values, see [ID3TagFilters.invertible].
  List<String> inverted = [];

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

  /// Assigns the new filter [value] to the [ID3TagFilters] identifier.
  void operator []=(String identifier, dynamic value) {
    switch (identifier) {
      case ID3TagFilters.artists:
        artists = value as List<String>;
        break;
      case ID3TagFilters.genres:
        genres = value as List<String>;
        break;
      case ID3TagFilters.albums:
        albums = value as List<String>;
        break;
      case ID3TagFilters.languages:
        languages = value as List<String>;
        break;
      case ID3TagFilters.groups:
        groups = value as List<String>;
        break;
      case ID3TagFilters.unassigned:
        unassigned = value as bool;
        break;
      case ID3TagFilters.instances:
        instances = value as List<String>;
        break;
      case ID3TagFilters.syncStates:
        syncStates = List<int>.from(value as List);
        break;
      case ID3TagFilters.backupStates:
        backupStates = List<int>.from(value as List);
        break;
      case ID3TagFilters.date:
        var range = value as DateTimeRange;
        startDate = range.start;
        endDate = range.end;
        break;
      case ID3TagFilters.folderView:
        startDate = null;
        endDate = null;
        isGrouped = value as bool;
        break;
    }
    notifyListeners();
  }

  /// Returns the saved values of the [ID3TagFilters] identifier.
  dynamic operator [](String identifier) {
    switch (identifier) {
      case ID3TagFilters.artists:
        return artists;
      case ID3TagFilters.genres:
        return genres;
      case ID3TagFilters.albums:
        return albums;
      case ID3TagFilters.languages:
        return languages;
      case ID3TagFilters.groups:
        return groups;
      case ID3TagFilters.unassigned:
        return unassigned;
      case ID3TagFilters.instances:
        return instances;
      case ID3TagFilters.syncStates:
        return syncStates;
      case ID3TagFilters.backupStates:
        return backupStates;
      case ID3TagFilters.date:
        return startDate != null && endDate != null
            ? DateTimeRange(start: startDate!, end: endDate!)
            : null;
      case ID3TagFilters.folderView:
        return isGrouped;
    }
  }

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

  /// Whether the filter [identifier] returns the entries matching none of its
  /// selected values.
  bool isInverted(String identifier) => inverted.contains(identifier);

  /// Sets whether the filter [identifier] returns the entries matching none of
  /// its selected values. Listeners are not notified.
  void setInverted(String identifier, bool value) {
    inverted.remove(identifier);
    if (value && ID3TagFilters.invertible.contains(identifier)) {
      inverted.add(identifier);
    }
  }

  /// Clears the filter value of the [identifier].
  void clear(String identifier) {
    setInverted(identifier, false);
    switch (identifier) {
      case ID3TagFilters.artists:
        artists.clear();
        break;
      case ID3TagFilters.genres:
        genres.clear();
        break;
      case ID3TagFilters.albums:
        albums.clear();
        break;
      case ID3TagFilters.languages:
        languages.clear();
        break;
      case ID3TagFilters.groups:
        groups.clear();
        break;
      case ID3TagFilters.unassigned:
        unassigned = false;
        break;
      case ID3TagFilters.instances:
        instances.clear();
        break;
      case ID3TagFilters.syncStates:
        syncStates.clear();
        break;
      case ID3TagFilters.backupStates:
        backupStates.clear();
        break;
      case ID3TagFilters.date:
        startDate = null;
        endDate = null;
        break;
      case ID3TagFilters.folderView:
        startDate = null;
        endDate = null;
        isGrouped = false;
        break;
    }
    notifyListeners();
  }

  /// Checks if the value of the [identifier] is not empty.
  bool isNotEmpty(String identifier) {
    return _isSet(identifier);
  }

  /// Tag filters, which narrow the shown records. The date is one of them,
  /// unless it is the shown folder.
  List<String> get _valueFilters => [
    ID3TagFilters.artists,
    ID3TagFilters.genres,
    ID3TagFilters.albums,
    ID3TagFilters.languages,
    ID3TagFilters.groups,
    ID3TagFilters.unassigned,
    ID3TagFilters.instances,
    ID3TagFilters.syncStates,
    ID3TagFilters.backupStates,
    if (!isGrouped) ID3TagFilters.date,
  ];

  /// Whether any filter narrows the shown records.
  bool get hasFilters => _valueFilters.any(_isSet);

  /// Clears all filters, which narrow the shown records, and keeps the folder
  /// view. Listeners are notified once.
  void clearFilters() {
    for (var identifier in _valueFilters) {
      setInverted(identifier, false);
    }
    artists.clear();
    genres.clear();
    albums.clear();
    languages.clear();
    groups.clear();
    unassigned = false;
    instances.clear();
    syncStates.clear();
    backupStates.clear();
    if (!isGrouped) {
      startDate = null;
      endDate = null;
    }
    notifyListeners();
  }

  bool _isSet(String identifier) {
    switch (identifier) {
      case ID3TagFilters.artists:
        return artists.isNotEmpty;
      case ID3TagFilters.genres:
        return genres.isNotEmpty;
      case ID3TagFilters.albums:
        return albums.isNotEmpty;
      case ID3TagFilters.languages:
        return languages.isNotEmpty;
      case ID3TagFilters.groups:
        return groups.isNotEmpty;
      case ID3TagFilters.unassigned:
        return unassigned;
      case ID3TagFilters.instances:
        return instances.isNotEmpty;
      case ID3TagFilters.syncStates:
        return syncStates.isNotEmpty;
      case ID3TagFilters.backupStates:
        return backupStates.isNotEmpty;
      case ID3TagFilters.date:
        return startDate != null;
      case ID3TagFilters.folderView:
        return isGrouped;
      default:
        return true;
    }
  }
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
