import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/groups/group.dart';

/// View model for the clients tag filter.
class ClientTagFilterViewModel extends ChangeNotifier {
  /// The active [ClientTagFilters].
  final ClientTagFilter tagFilter;

  /// Initializes the view model.
  ClientTagFilterViewModel(this.tagFilter);

  /// Clears the filter value of the [identifier].
  void clear(String identifier) async {
    tagFilter.clear(identifier);
    notifyListeners();
  }

  /// Clears all filters.
  void clearFilters() {
    tagFilter.clearFilters();
    notifyListeners();
  }

  /// Updates the tag filter [identifier] with the [selectedValues]. Clients
  /// matching none of the values are loaded, if [inverted] is set.
  Future updateFilter(
    String identifier,
    dynamic selectedValues, {
    bool inverted = false,
  }) async {
    tagFilter.setInverted(identifier, inverted);
    tagFilter[identifier] = selectedValues;
    notifyListeners();
  }

  /// Loads data by [identifier] function.
  Future<ModelList> load(
    String identifier, {
    String? filter,
    int? offset,
    int? take,
  }) async {
    switch (identifier) {
      case ClientTagFilters.groups:
        return GroupService.getInstance().getGroups(filter, offset, take);
    }

    throw UnimplementedError();
  }
}
