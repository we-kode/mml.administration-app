import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/models/client.dart';
import 'package:mml_admin/models/client_registration.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/clients.dart';
import 'package:mml_admin/services/group.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/registration.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/user.dart';
import 'package:signalr_pure/signalr_pure.dart';

/// View model for the register client dialog.
class ClientsRegisterViewModel extends ChangeNotifier {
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

    final messenger = MessengerService.getInstance();

    try {
      await _socket!.connect();
    } on HttpException catch (e) {
      if (e.statusCode != HttpStatus.unauthorized) {
        messenger.showMessage(messenger.unexpectedError(e.message));
        if (context.mounted) Navigator.of(_context).pop(false);
        return false;
      }

      await UserService.getInstance().refreshToken();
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
    final messenger = MessengerService.getInstance();
    messenger.showMessage(
      messenger.unexpectedError(locales.retrieveTokenFailed),
    );
    Navigator.of(_context).pop(false);
  }

  /// Updates the registered client or aborts, if the user cancels the operation.
  void saveClient() async {
    var nav = Navigator.of(_context);

    showProgressIndicator();

    if (client == null || !formKey.currentState!.validate()) {
      RouterService.getInstance().navigatorKey.currentState!.pop();
      return;
    }

    formKey.currentState!.save();

    var shouldClose = false;

    try {
      await _service.updateClient(client!);
      shouldClose = true;
    } on DioException catch (e) {
      var statusCode = e.response?.statusCode;

      if (statusCode == HttpStatus.notFound) {
        var messenger = MessengerService.getInstance();
        messenger.showMessage(messenger.notFound);
        shouldClose = true;
      }
    } finally {
      RouterService.getInstance().navigatorKey.currentState!.pop();

      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Loads all groups from the server.
  Future<ModelList> getGroups() async {
    return await _groupService.getGroups(null, 0, -1);
  }

  /// Closes the view if user aborts registration view.
  void abort() async {
    var nav = Navigator.of(_context);
    showProgressIndicator();
    await _socket?.close();
    RouterService.getInstance().navigatorKey.currentState!.pop();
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
      if (e is DioException && e.response?.statusCode == HttpStatus.notFound) {
        var messenger = MessengerService.getInstance();
        messenger.showMessage(messenger.notFound);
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
        showProgressIndicator();
        var client = similarClients[index];
        await _service.deleteClients(
          List<ModelBase>.of({client!})
              .map<String>((ModelBase e) => (e as Client).getIdentifier())
              .toList(),
        );
        removeSimilarClient(index);
        RouterService.getInstance().navigatorKey.currentState!.pop();
      } catch (e) {
        RouterService.getInstance().navigatorKey.currentState!.pop();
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
      showProgressIndicator();
      var client = similarClients[index] as Client;
      await _service.transferData(
        client.getIdentifier(),
        this.client!.getIdentifier(),
      );
      this.client!.groups = client.groups;
      removeSimilarClient(index);
      RouterService.getInstance().navigatorKey.currentState!.pop();
    } catch (e) {
      RouterService.getInstance().navigatorKey.currentState!.pop();
      MessengerService.getInstance().showMessage(locales.assignFailed);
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
        showProgressIndicator();
        var client = similarClients[index] as Client;
        await _service.transferDataAndDelete(
          client.getIdentifier(),
          this.client!.getIdentifier(),
        );
        this.client!.groups = client.groups;
        removeSimilarClient(index);
        RouterService.getInstance().navigatorKey.currentState!.pop();
      } catch (e) {
        RouterService.getInstance().navigatorKey.currentState!.pop();
        MessengerService.getInstance().showMessage(
          locales.favoritesTransferFailed,
        );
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
