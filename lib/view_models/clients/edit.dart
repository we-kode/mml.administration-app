import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/clients/client_approval.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model for the edit client screen.
class ClientsEditViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors, ClientApproval {
  /// [ClientService] used to load data for the client editing screen.
  final ClientService _service = ClientService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether the names of the client can be changed.
  /// Whether the admin may approve or reject the client, because it waits.
  bool get canApprove =>
      client.isPending && _permissions.can([Permissions.clientsRegister]);

  @override
  ClientService get clientService => _service;

  @override
  Client? get pendingClient => client;

  /// Whether the admin may change the name and the device.
  bool get canEdit => _permissions.can([Permissions.clientsEdit]);

  /// Whether groups can be assigned.
  bool get canAssignGroups =>
      _permissions.can([Permissions.clientsAssignGroups]);

  /// [GroupService] used to load data for the groups of the client editing
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Name of display name field in the errors response.
  final String displayNameField = 'DisplayName';

  /// Name of device name field in the errors response.
  final String deviceNameField = 'Device';

  /// Name of the groups field in the errors response.
  final String groupsField = 'Groups';

  /// Locales of the application.
  late AppLocalizations locales;

  /// The client to be edited
  late Client client;

  /// Flag that indicates whether the client is successful loaded.
  bool clientLoadedSuccessfully = false;

  /// Initialize the edit client view model.
  Future<bool> init(BuildContext context, String? clientId) async {
    locales = AppLocalizations.of(context)!;
    return loadForm(context, () async {
      client = await _service.getClient(clientId!);
      clientLoadedSuccessfully = true;
      notifyListeners();
    });
  }

  /// Validates the given [displayName] and returns an error message or null if
  /// the [displayName] is valid.
  String? validateDisplayName(String? displayName) {
    var error = (client.displayName ?? '').isNotEmpty
        ? null
        : locales.invalidDisplayName;
    return withBackendErrors(displayNameField, error);
  }

  /// Validates the given [deviceIdentifier] and returns an error message or
  /// null if the [deviceIdentifier] is valid.
  String? validateDeviceIdentifier(String? deviceIdentifier) {
    var error = (client.deviceIdentifier ?? '').isNotEmpty
        ? null
        : locales.invalidDeviceName;
    return withBackendErrors(deviceNameField, error);
  }

  /// Returns the backend errors for the group field or null if there are no
  /// validation errors.
  String? validateGroups(List<Group>? groups) {
    String? error;
    return withBackendErrors(groupsField, error);
  }

  /// Updates the client and returns whether the form is done.
  Future<bool> saveClient() async =>
      clientLoadedSuccessfully &&
      await saveForm(formKey, () => _service.updateClient(client));

  /// Loads all groups from the server.
  Future<ModelList> getGroups() async {
    return await _groupService.getGroups(null, 0, -1);
  }
}
