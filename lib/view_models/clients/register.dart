import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_registration.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/clients/registration.dart';
import 'package:signalr_pure/signalr_pure.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model for the register client dialog.
class ClientsRegisterViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  final MessengerService _messengerService = MessengerService.getInstance();

  /// [ClientService] used to load data for the client registration dialog.
  final ClientService _service;

  /// Initializes the view model. The [service] can be replaced in tests.
  ClientsRegisterViewModel({ClientService? service})
    : _service = service ?? ClientService.getInstance();

  /// [GroupService] used to load data for the groups of the client register
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Current build context.
  late BuildContext _context;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Socket connection to the server.
  RegistrationService? _socket;

  /// [RegistrationState] of the current process.
  RegistrationState _state = RegistrationState.scan;

  /// The new [Client].
  ///
  /// If the client is not registered yet the value will be null.
  Client? client;

  /// [ClientRegistration] Information needed by the user to register a new client.
  ClientRegistration? registration;

  /// Clients with similiar display name.
  ModelList similarClients = ModelList(List.empty(growable: true), 0, 0);

  /// Initialize the registration client view model.
  Future<bool> init(BuildContext context) async {
    _context = context;
    locales = AppLocalizations.of(context)!;
    _socket = RegistrationService(
      onUpdate: (tokenInfo) => updateCode(tokenInfo),
      onRegistered: (clientId) => registerClient(clientId),
    );

    try {
      await _socket!.connect();
    } on HttpException catch (e) {
      if (e.statusCode != HttpStatus.unauthorized) {
        _messengerService.showMessage(
          _messengerService.unexpectedError(e.message),
        );
        if (context.mounted) Navigator.of(_context).pop(false);
        return false;
      }

      await AuthService.getInstance().refreshToken();
      try {
        await _socket!.connect();
      } catch (_) {
        _closeOnError();
      }
    } catch (_) {
      _closeOnError();
    }

    return true;
  }

  // on errors close Dialog
  void _closeOnError() {
    _messengerService.showMessage(
      _messengerService.unexpectedError(locales.retrieveTokenFailed),
    );
    Navigator.of(_context).pop(false);
  }

  /// Updates the registered client or aborts, if the user cancels the operation.
  Future<void> saveClient() async {
    var nav = Navigator.of(_context);
    if (client != null &&
        await saveForm(formKey, () => _service.updateClient(client!))) {
      nav.pop(true);
    }
  }

  /// Loads all groups from the server.
  Future<ModelList> getGroups() async {
    return await _groupService.getGroups(null, 0, -1);
  }

  /// Closes the view if user aborts registration view.
  void abort() async {
    var nav = Navigator.of(_context);
    await withProgress(() async => _socket?.close());
    nav.pop(false);
  }

  @override
  void dispose() {
    _socket?.close();
    super.dispose();
  }

  /// Validates the given [displayName] and returns an error message or null if
  /// the [displayName] is valid.
  String? validateDisplayName(String? displayName) {
    return (client?.displayName ?? '').isNotEmpty
        ? null
        : locales.invalidDisplayName;
  }

  /// Validates the given [deviceIdentifier] and returns an error message or null if
  /// the [deviceIdentifier] is valid.
  String? validateDeviceIdentifier(String? deviceIdentifier) {
    return (client?.deviceIdentifier ?? '').isNotEmpty
        ? null
        : locales.invalidDeviceName;
  }

  /// Updates the [ClientRegistration] information if the token was updated.
  void updateCode(ClientRegistration tokenInfo) {
    registration = tokenInfo;
    notifyListeners();
  }

  /// Inititales the just registered [Client] to update its information.
  void registerClient(String clientId) async {
    try {
      client = await _service.getClient(clientId);
      _state = RegistrationState.success;
      notifyListeners();
    } catch (e) {
      if (e is DioException && e.isNotFound) {
        _messengerService.showMessage(_messengerService.notFound);
      }
      _state = RegistrationState.error;
      notifyListeners();
    }
  }

  /// Stops the playing animation.
  Future stopAnimation() async {
    similarClients = await _service.getClients(
      client!.displayName,
      0,
      null,
      null,
    );
    similarClients.removeWhere(
      (element) => element!.getIdentifier() == client!.clientId,
    );
    _state = similarClients.isNotEmpty
        ? RegistrationState.preCheck
        : RegistrationState.register;
    notifyListeners();
  }

  /// Next screen when precheck of existing clients finished.
  Future preCheckFinished() async {
    _state = RegistrationState.register;
    notifyListeners();
  }

  /// Function called when error animation stops.
  Future stopErrorAnimation() async {
    Navigator.pop(_context, true);
  }

  /// Returns the current [state] of the registration process.
  RegistrationState get state {
    return _state;
  }

  /// Removes the similar client at [index] and continues with the
  /// registration form when no similar client is left.
  @visibleForTesting
  void removeSimilarClient(int index) {
    similarClients.removeAt(index);
    if (similarClients.isEmpty) {
      _state = RegistrationState.register;
    }
  }

  /// Deletes one client from list.
  Future<bool> deleteClient(int index, BuildContext context) async {
    var shouldDelete = await showDeleteDialog(context);

    if (shouldDelete) {
      try {
        var client = similarClients[index];
        await withProgress(
          () => _service.deleteClients(
            List<ModelBase>.of({client!})
                .map<String>((ModelBase e) => (e as Client).getIdentifier())
                .toList(),
          ),
        );
        removeSimilarClient(index);
      } catch (e) {
        // Do not reload list on error!
        return false;
      }
    }

    notifyListeners();
    return shouldDelete;
  }

  /// Copies the groups, the favorites and the personal settings of the similar
  /// client at [index] to the new client. Both clients stay registered and
  /// independent of each other.
  Future<bool> assignClient(int index) async {
    try {
      var client = similarClients[index] as Client;
      await withProgress(
        () => _service.transferData(
          client.getIdentifier(),
          this.client!.getIdentifier(),
        ),
      );
      this.client!.groups = client.groups;
      removeSimilarClient(index);
    } catch (e) {
      _messengerService.showMessage(locales.assignFailed);
      return false;
    }

    notifyListeners();
    return true;
  }

  /// Assumes the groups, the favorites and the personal settings of the similar
  /// client at [index] for the new client and deletes the similar client. The
  /// similar client is kept, if its data can not be transferred.
  Future<bool> assignAndDeleteClient(int index, BuildContext context) async {
    var shouldDelete = await showDeleteDialog(
      context,
      message: locales.assignAndRemoveConfirmation,
    );

    if (shouldDelete) {
      try {
        var client = similarClients[index] as Client;
        await withProgress(
          () => _service.transferDataAndDelete(
            client.getIdentifier(),
            this.client!.getIdentifier(),
          ),
        );
        this.client!.groups = client.groups;
        removeSimilarClient(index);
      } catch (e) {
        _messengerService.showMessage(locales.favoritesTransferFailed);
        // Do not reload list on error!
        return false;
      }
    }

    notifyListeners();
    return shouldDelete;
  }
}

/// State of the registration process.
enum RegistrationState { scan, register, error, success, preCheck }
