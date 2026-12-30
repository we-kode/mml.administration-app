import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/services/clients/client_status.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model for the app clients overview screen.
class ClientsViewModel extends ChangeNotifier with DisposableNotifier {
  /// Route for the app clients overview screen.
  static String route = '/clients';

  /// Set to open the registration of a device, as soon as the list shows.
  static final ValueNotifier<bool> registerRequested = ValueNotifier(false);

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether clients can be registered.
  bool get canRegister => _permissions.can([Permissions.clientsRegister]);

  /// Whether the names or the groups of clients can be changed.
  bool get canEdit => _permissions.can([
    Permissions.clientsEdit,
    Permissions.clientsAssignGroups,
  ]);

  /// Whether clients can be deleted.
  bool get canDelete => _permissions.can([Permissions.clientsDelete]);

  /// Whether groups can be assigned.
  bool get canAssignGroups =>
      _permissions.can([Permissions.clientsAssignGroups]);

  /// [ClientService] used to load data for the client overview screen.
  final ClientService _service = ClientService.getInstance();

  /// Whether the server knows the online status of the clients.
  bool onlineSupported = false;

  /// Number of the clients, which match the filters.
  int clientCount = 0;

  /// filters set for clients.
  ClientTagFilter tagFilter = ClientTagFilter();

  /// [GroupService] used to load data for the groups of the client editing
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Available groups.
  late ModelList groups;

  /// Initializes the view model.
  Future<bool> init(BuildContext context) {
    return Future.microtask(() async {
      groups = await _groupService.getGroups(null, 0, -1);
      return true;
    });
  }

  /// Loads the clients with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> loadClients({
    String? filter,
    int? offset,
    int? take,
    Subfilter? subfilter,
  }) async {
    final clients = await _service.getClients(
      filter,
      offset,
      take,
      subfilter as ClientTagFilter?,
    );
    for (var client in clients.whereType<Client>()) {
      if (client.status case var status?) {
        onlineSupported = true;
        ClientStatusService.getInstance().update(client.clientId!, status);
      }
    }
    tagFilter = subfilter!;
    clientCount = clients.totalCount;
    notifyListeners();
    return clients;
  }

  /// Deletes the clients with the passed [clients] or or aborts, if the user
  /// cancels the operation.
  Future<bool> deleteClients<T>(List<T> clients, BuildContext context) async {
    var shouldDelete = await showDeleteDialog(context);

    if (shouldDelete) {
      try {
        await withProgress(
          () => _service.deleteClients(
            clients
                .map<String>((T e) => (e as Client).getIdentifier())
                .toList(),
          ),
        );
      } catch (e) {
        // Do not reload list on error!
        return false;
      }
    }

    return shouldDelete;
  }

  /// Updates the groups of the [item].
  Future<void> groupsChanged(
    ModelBase item,
    List<ModelBase> changedGroups,
  ) async {
    (item as Client).groups = changedGroups.map((e) => e as Group).toList();
    await _service.updateClient(item);
  }

  /// Assigns groups to clients.
  Future assignGroups<T>(
    List<T> clients,
    List<String> initialGroups,
    List<String> selectedGroups,
  ) async {
    await _service.assignClients(
      clients.map((e) => (e as Client).clientId!).toList(),
      initialGroups,
      selectedGroups,
    );
  }

  /// Load available groups.
  Future<ModelList> loadGroups() async {
    return groups;
  }

  /// Loads the assigned groups.
  Future<List<String>> loadAssignedGroups(List<String> clients) async {
    var groups = await _service.assignedGroups(clients);

    return groups.map((e) => (e as Group).id!).toList();
  }
}
