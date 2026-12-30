import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/common/tag_filter.dart';

part 'client_tag_filter.g.dart';

/// Client tag filter.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ClientTagFilter extends TagFilter {
  /// Ids of groups tags.
  List<String> groups = [];

  /// Shows only new clients
  bool onlyNew = false;

  /// Shows only inactive clients
  bool inactive = false;

  /// Shows only clients, which are online.
  bool online = false;

  /// Whether only clients, which wait for the approval, should be shown.
  bool pending = false;

  /// Initializes the model.
  ClientTagFilter({
    List<String>? groups,
    this.onlyNew = false,
    this.inactive = false,
    this.online = false,
    this.pending = false,
  }) {
    this.groups = groups ?? [];
  }

  /// Converts a json object/map to the model.
  factory ClientTagFilter.fromJson(Map<String, dynamic> json) =>
      _$ClientTagFilterFromJson(json);

  /// Converts the current model to a json object/map.
  Map<String, dynamic> toJson() => _$ClientTagFilterToJson(this);

  @override
  void setValue(String identifier, dynamic value) {
    switch (identifier) {
      case ClientTagFilters.groups:
        groups = value as List<String>;
      case ClientTagFilters.onlyNew:
        onlyNew = value as bool;
      case ClientTagFilters.inactive:
        inactive = value as bool;
      case ClientTagFilters.online:
        online = value as bool;
      case ClientTagFilters.pending:
        pending = value as bool;
    }
  }

  @override
  dynamic operator [](String identifier) => switch (identifier) {
    ClientTagFilters.groups => groups,
    ClientTagFilters.onlyNew => onlyNew,
    ClientTagFilters.inactive => inactive,
    ClientTagFilters.online => online,
    ClientTagFilters.pending => pending,
    _ => null,
  };

  @override
  bool isInvertible(String identifier) =>
      ClientTagFilters.invertible.contains(identifier);

  @override
  List<String> get valueFilters => const [
    ClientTagFilters.groups,
    ClientTagFilters.onlyNew,
    ClientTagFilters.inactive,
    ClientTagFilters.online,
    ClientTagFilters.pending,
  ];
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

  /// Clients, which wait for the approval.
  static const String pending = "pending";

  /// Identifiers of the filters, whose selected values can be excluded.
  static const List<String> invertible = [groups];
}
