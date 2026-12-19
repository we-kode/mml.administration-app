import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/group.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/permissions.dart';

/// View model of the livestream overview, which keeps the livestream hub
/// connected while it is shown.
class LiveStreamsViewModel extends ChangeNotifier {
  /// Route for the records overview screen.
  static String route = '/livestreams';

  final RouterService _routerService = RouterService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether livestreams can be created.
  bool get canCreate => _permissions.can([Permissions.livestreamsCreate]);

  /// Whether livestreams can be opened.
  bool get canEdit => _permissions.can([
    Permissions.livestreamsEdit,
    Permissions.livestreamsControl,
    Permissions.livestreamsCredentials,
  ]);

  /// Whether livestreams can be deleted.
  bool get canDelete => _permissions.can([Permissions.livestreamsDelete]);

  /// Whether groups can be assigned.
  bool get canAssignGroups =>
      _permissions.can([Permissions.livestreamsAssignGroups]);

  /// [LivestreamService] used to load data for the livestream overview.
  final LivestreamService _service = LivestreamService.getInstance();

  /// [GroupService] used to load data for the groups of the client editing
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  final LivestreamHubService _hub = LivestreamHubService.getInstance();

  /// Available groups.
  late ModelList groups;

  /// Whether the server supports livestream sources, false for servers before
  /// 4.1.0.
  bool supported = false;

  bool _retained = false;

  /// Initializes the view model.
  Future<bool> init(BuildContext context) {
    return Future.microtask(() async {
      supported = await _service.getCapabilities() != null;
      if (supported && !_retained) {
        _retained = true;
        _hub.retain();
      }
      groups = await _groupService.getMediaGroups(null, 0, -1);
      return true;
    });
  }

  @override
  void dispose() {
    if (_retained) {
      _hub.release();
    }
    super.dispose();
  }

  /// Loads the livestreams.

  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    Subfilter? subfilter,
  }) async {
    return _service.get(filter, offset, take);
  }

  /// Deletes [items].
  Future<bool> delete<T>(BuildContext context, List<T> items) async {
    var shouldDelete = await showDeleteDialog(context);

    if (shouldDelete && items.isNotEmpty) {
      try {
        showProgressIndicator();
        await _service.delete(
          items
              .map<String>((T e) => (e as Livestream).getIdentifier())
              .toList(),
        );
        _routerService.navigatorKey.currentState!.pop();
      } catch (e) {
        _routerService.navigatorKey.currentState!.pop();
        // Do not reload list on error!
        return false;
      }
    }

    return shouldDelete;
  }

  /// Updates the groups of the [item].
  void groupsChanged(ModelBase item, List<ModelBase> changedGroups) async {
    var stream = item as Livestream;
    var initialGroups = stream.groups.map((group) => group.id!).toList();
    stream.groups = changedGroups.map((e) => e as Group).toList();
    _service.assign(
      [stream.recordId!],
      initialGroups,
      stream.groups.map((group) => group.id!).toList(),
    );
  }

  /// Assigns groups to records.
  Future assignGroups<T>(
    List<T> clients,
    List<String> initialGroups,
    List<String> selectedGroups,
  ) async {
    await _service.assign(
      clients.map((e) => (e as Livestream).recordId!).toList(),
      initialGroups,
      selectedGroups,
    );
  }

  /// Load available groups.
  Future<ModelList> loadGroups() async {
    return groups;
  }

  /// Loads the assigned groups.
  Future<List<String>> loadAssignedGroups(List<String> items) async {
    var groups = await _service.assignedGroups(items);

    return groups.map((e) => (e as Group).id!).toList();
  }
}
