import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/view_models/common/tag_filter.dart';

/// View model for the clients tag filter.
class ClientTagFilterViewModel extends TagFilterViewModel<ClientTagFilter> {
  /// Initializes the view model.
  ClientTagFilterViewModel(super.tagFilter);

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
