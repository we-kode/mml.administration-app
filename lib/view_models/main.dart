import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/client_status.dart';
import 'package:mml_admin/services/federation_events.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/admin_settings.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/statistics.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/sync/overview.dart';

/// View model for the main screen.
class MainViewModel extends ChangeNotifier {
  /// Route of the main screen.
  static String route = '/';

  final AiService _aiService = AiService.getInstance();
  final ClientStatusService _clientStatusService =
      ClientStatusService.getInstance();
  final FederationEventService _federationEventService =
      FederationEventService.getInstance();
  final PermissionService _permissions = PermissionService.getInstance();
  final StatisticsService _statisticsService = StatisticsService.getInstance();
  final StorageService _storageService = StorageService.getInstance();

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

  /// The currently selected route of the navigation.
  String _selectedRoute = '';

  /// Value notifier that indicates if an update of the sync module is available.
  final ValueNotifier<bool> syncUpdateAvailable = ValueNotifier(false);

  StreamSubscription<FederationEvent>? _federationEvents;

  /// The running or finished start of the services.
  Future<void>? _started;

  /// Whether the optional services are running, which need a permission.
  bool _federationRunning = false;
  bool _storageRunning = false;
  bool _clientStatusRunning = false;

  /// Initializes the view model.
  Future<bool> init(BuildContext context) async {
    _context = context;
    locales = AppLocalizations.of(_context)!;
    await (_started ??= _start());
    return true;
  }

  Future<void> _start() async {
    AdminSettingsService.getInstance();
    // Those of an admin signed in before must not remain, if loading fails.
    // Widgets are being built now, so the listeners are notified afterwards.
    await Future.microtask(_permissions.clear);
    await _permissions.load();
    if (_disposed) {
      return;
    }

    _permissions.permissions.addListener(_onPermissionsChanged);
    _selectedRoute = routes.first;
    _federationEvents = _federationEventService.events.listen(
      _onFederationEvent,
    );
    _updateServices();
    _statisticsService.status.addListener(_onStatisticsChanged);
    _statisticsService.refresh();
    _aiService.status.addListener(_onAiChanged);
    _aiService.refresh();
  }

  /// Starts the services the admin has the permission for and stops the
  /// others, so they do not cause rejected requests.
  void _updateServices() {
    var federation = _permissions.can(
      _routerService.routePermissions[SyncOverviewViewModel.route]!,
    );
    if (federation != _federationRunning) {
      _federationRunning = federation;
      federation
          ? _federationEventService.connect()
          : _federationEventService.close();
    }

    var storage = _permissions.can([Permissions.settingsStorage]);
    if (storage != _storageRunning) {
      _storageRunning = storage;
      storage ? _storageService.start() : _storageService.stop();
    }

    var clientStatus = _permissions.can([Permissions.clientsView]);
    if (clientStatus != _clientStatusRunning) {
      _clientStatusRunning = clientStatus;
      clientStatus
          ? _clientStatusService.connect()
          : _clientStatusService.close();
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _federationEvents?.cancel();
    _federationEventService.close();
    _storageService.stop();
    _clientStatusService.close();
    _statisticsService.status.removeListener(_onStatisticsChanged);
    _aiService.status.removeListener(_onAiChanged);
    _permissions.permissions.removeListener(_onPermissionsChanged);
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

    if (_selectedRoute != SyncOverviewViewModel.route) {
      syncUpdateAvailable.value = true;
    }

    if (event.type == FederationEventType.requestReceived) {
      MessengerService.getInstance().showMessage(
        locales.registrationReceived(event.peer?.instance ?? ''),
      );
    }
  }

  /// State of the statistics or null, if the server does not support them.
  StatisticsStatus? get statistics => _statisticsService.status.value;

  /// Whether the AI page is shown, which it is only while the AI processing
  /// is enabled.
  bool get isAiShown => _aiService.status.value?.enabled ?? false;

  /// Routes of the navigation. The statistics are left out, if the server does
  /// not support them, the AI page, if the AI processing is not enabled.
  /// Pages the admin has no permission for are left out as well.
  List<String> get routes => [
    for (var route in _routerService.nestedRoutes.keys)
      if (_isShown(route)) route,
  ];

  bool _isShown(String route) {
    if (route == StatisticsViewModel.route &&
        _statisticsService.status.value == null) {
      return false;
    }

    if (route == AiViewModel.route && !isAiShown) {
      return false;
    }

    if (route == RolesOverviewViewModel.route && !_permissions.rolesSupported) {
      return false;
    }

    var required = _routerService.routePermissions[route];
    return required == null || _permissions.can(required);
  }

  /// Sets the actual screens [index] as selected.
  set selectedIndex(int index) {
    _selectedRoute = routes[index];
    notifyListeners();
    if (_selectedRoute == SyncOverviewViewModel.route) {
      syncUpdateAvailable.value = false;
    }
  }

  /// Returns index of the actual selected page.
  int get selectedIndex {
    var index = routes.indexOf(_selectedRoute);
    return index < 0 ? 0 : index;
  }

  /// Leaves the statistics, when they are disabled or not supported anymore,
  /// and updates the navigation.
  void _onStatisticsChanged() {
    var status = _statisticsService.status.value;
    if (_selectedRoute == StatisticsViewModel.route &&
        (status == null || !status.enabled)) {
      selectedIndex = 0;
      loadPage();
      return;
    }

    notifyListeners();
  }

  /// Leaves the AI page, when the AI processing is disabled, and updates the
  /// navigation. The selected page is kept, although its index changes.
  void _onAiChanged() {
    if (_selectedRoute == AiViewModel.route && !isAiShown) {
      selectedIndex = 0;
      loadPage();
      return;
    }

    notifyListeners();
  }

  /// Leaves the selected page, when the admin lost the permission for it, and
  /// updates the navigation.
  void _onPermissionsChanged() {
    _updateServices();
    if (!routes.contains(_selectedRoute)) {
      _selectedRoute = routes.first;
      notifyListeners();
      loadPage();
      return;
    }

    notifyListeners();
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
    state?.pushReplacementNamed(_selectedRoute);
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
