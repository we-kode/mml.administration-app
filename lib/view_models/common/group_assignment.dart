import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';

/// Assigns groups to the selected items of a list.
mixin GroupAssignment {
  /// Groups, which can be assigned.
  ModelList get groups;

  /// Loads the groups assigned to any of the [items].
  Future<Iterable> getAssignedGroups(List items);

  /// Assigns groups to the [items]: each keeps those of its groups, which are
  /// in [initialGroups], and gets the [selectedGroups].
  Future<void> assignGroups(
    List items,
    List<String> initialGroups,
    List<String> selectedGroups,
  );

  /// Loads the ids of the groups assigned to any of the [items].
  Future<List<String>> loadAssignedGroups(List items) async => [
    for (var group in await getAssignedGroups(items)) (group as Group).id!,
  ];
}
