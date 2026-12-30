import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/common/subfilter.dart';

part 'client_tag_filter.g.dart';

/// Client tag filter.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ClientTagFilter extends Subfilter {
  /// Ids of groups tags.
  List<String> groups = [];

  /// Shows only new clients
  bool onlyNew = false;

  /// Shows only inactive clients
  bool inactive = false;

  /// Shows only clients, which are online.
  bool online = false;

  /// Identifiers of the filters, which return the entries matching none of
  /// their selected values, see [ClientTagFilters.invertible].
  List<String> inverted = [];

  /// Initializes the model.
  ClientTagFilter({
    List<String>? groups,
    this.onlyNew = false,
    this.inactive = false,
    this.online = false,
  }) {
    this.groups = groups ?? [];
  }

  /// Converts a json object/map to the model.
  factory ClientTagFilter.fromJson(Map<String, dynamic> json) =>
      _$ClientTagFilterFromJson(json);

  /// Converts the current model to a json object/map.
  Map<String, dynamic> toJson() => _$ClientTagFilterToJson(this);

  /// Assigns the new filter [value] to the [ClientTagFilters] identifier.
  void operator []=(String identifier, dynamic value) {
    switch (identifier) {
      case ClientTagFilters.groups:
        groups = value as List<String>;
        break;
      case ClientTagFilters.onlyNew:
        onlyNew = value as bool;
        break;
      case ClientTagFilters.inactive:
        inactive = value as bool;
        break;
      case ClientTagFilters.online:
        online = value as bool;
        break;
    }
    notifyListeners();
  }

  /// Returns the saved values of the [ClientTagFilters] identifier.
  dynamic operator [](String identifier) {
    switch (identifier) {
      case ClientTagFilters.groups:
        return groups;
      case ClientTagFilters.onlyNew:
        return onlyNew;
      case ClientTagFilters.inactive:
        return inactive;
      case ClientTagFilters.online:
        return online;
    }
  }

  /// Whether the filter [identifier] returns the entries matching none of its
  /// selected values.
  bool isInverted(String identifier) => inverted.contains(identifier);

  /// Sets whether the filter [identifier] returns the entries matching none of
  /// its selected values. Listeners are not notified.
  void setInverted(String identifier, bool value) {
    inverted.remove(identifier);
    if (value && ClientTagFilters.invertible.contains(identifier)) {
      inverted.add(identifier);
    }
  }

  /// Clears the filter value of the [identifier].
  void clear(String identifier) {
    setInverted(identifier, false);
    switch (identifier) {
      case ClientTagFilters.groups:
        groups.clear();
        break;
      case ClientTagFilters.onlyNew:
        onlyNew = false;
        break;
      case ClientTagFilters.inactive:
        inactive = false;
        break;
      case ClientTagFilters.online:
        online = false;
        break;
    }
    notifyListeners();
  }

  /// Whether any filter narrows the shown clients.
  bool get hasFilters => groups.isNotEmpty || onlyNew || inactive || online;

  /// Clears all filters. Listeners are notified once.
  void clearFilters() {
    inverted.clear();
    groups = [];
    onlyNew = false;
    inactive = false;
    online = false;
    notifyListeners();
  }

  /// Checks if the value of the [identifier] is not empty.
  bool isNotEmpty(String identifier) {
    switch (identifier) {
      case ClientTagFilters.groups:
        return groups.isNotEmpty;
      case ClientTagFilters.onlyNew:
        return onlyNew;
      case ClientTagFilters.inactive:
        return inactive;
      case ClientTagFilters.online:
        return online;
      default:
        return true;
    }
  }
}

/// Holds the tags identifiers on which clients can be fitlered.
abstract class ClientTagFilters {
  /// Languages tag identifier.
  static const String groups = "groups";

  /// Only new tag identifier,
  static const String onlyNew = "onlyNew";

  /// Inactive tag identifier,
  static const String inactive = "inactive";

  /// Online tag identifier.
  static const String online = "online";

  /// Identifiers of the filters, whose selected values can be excluded.
  static const List<String> invertible = [groups];
}
