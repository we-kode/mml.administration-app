import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/services/federation_events.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/view_models/sync/overview.dart';

/// View model for the main screen.
class MainViewModel extends ChangeNotifier {
  /// Route of the main screen.
  static String route = '/';

  /// The repository url to which the app belongs to.
  static String repository = '';

  /// The name of the released file without version, platform and extension.
  static String fileName = '';

  /// The uri where the changelog can be found;
  static String changeLogUri =
      'https://api.github.com/repos/we-kode/mml.administration-app/releases/tags/';

  /// The uri of the binary.
  static String binaryUri = 'https://github.com/$repository/releases/download/';

  /// The uri of the latest version endoint.
  static String latestVersionUri =
      'https://api.github.com/repos/$repository/releases/latest';

  late BuildContext _context;

  /// Locales of the app.
  late AppLocalizations locales;

  /// [RouterService].
  final RouterService _routerService = RouterService.getInstance();

  /// Index of the currently selected route.
  int _selectedIndex = 0;

  /// Value notifier that indicates if an update of the sync module is available.
  final ValueNotifier<bool> syncUpdateAvailable = ValueNotifier(false);
  late int _syncRouteIndex;

  StreamSubscription<FederationEvent>? _federationEvents;

  /// Initializes the view model.
  Future<bool> init(BuildContext context) async {
    _context = context;
    locales = AppLocalizations.of(_context)!;
    _syncRouteIndex = _routerService.nestedRoutes.keys.toList().indexOf(
      SyncOverviewViewModel.route,
    );
    if (_federationEvents == null) {
      var federationEvents = FederationEventService.getInstance();
      _federationEvents = federationEvents.events.listen(_onFederationEvent);
      federationEvents.connect();
      StorageService.getInstance().start();
    }
    return Future<bool>.microtask(() async {
      return true;
    });
  }

  @override
  void dispose() {
    _federationEvents?.cancel();
    FederationEventService.getInstance().close();
    StorageService.getInstance().stop();
    syncUpdateAvailable.dispose();
    super.dispose();
  }

  void _onFederationEvent(FederationEvent event) {
    var isNewEntry =
        event.type == FederationEventType.requestReceived ||
        (event.type == FederationEventType.auditAdded &&
            (event.entry?.isNotable ?? false));
    if (!isNewEntry) {
      return;
    }

    if (_selectedIndex != _syncRouteIndex) {
      syncUpdateAvailable.value = true;
    }

    if (event.type == FederationEventType.requestReceived) {
      MessengerService.getInstance().showMessage(
        locales.registrationReceived(event.peer?.instance ?? ''),
      );
    }
  }

  /// Sets the actual screens [index] as selected.
  set selectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
    if (_selectedIndex == _syncRouteIndex) {
      syncUpdateAvailable.value = false;
    }
  }

  /// Returns index of the actual selected page.
  int get selectedIndex {
    return _selectedIndex;
  }

  /// Logouts the user.
  void logout() async {
    showProgressIndicator();
    await UserService.getInstance().logout();
  }

  /// Loads the selected page of the navigation.
  void loadPage() {
    // Get the nested navigator state to change the nested route.
    NavigatorState? state;
    _context.visitChildElements((element) {
      element.visitChildElements((element) {
        element.visitChildElements((element) {
          element.visitChildElements((element) {
            if (element.widget is Navigator) {
              state = (element as StatefulElement).state as NavigatorState;
            }
          });
        });
      });
    });
    var route = _routerService.nestedRoutes.keys.elementAt(_selectedIndex);
    state?.pushReplacementNamed(route);
  }

  /// Returns the extension of the file depending on the operating system.
  static String get extension {
    if (Platform.isWindows) {
      return '.msix';
    } else if (Platform.isMacOS) {
      return '.dmg';
    }

    return '.zip';
  }
}
