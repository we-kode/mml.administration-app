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
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/statistics.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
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

  /// The currently selected route of the navigation.
  String _selectedRoute = '';

  /// Value notifier that indicates if an update of the sync module is available.
  final ValueNotifier<bool> syncUpdateAvailable = ValueNotifier(false);

  StreamSubscription<FederationEvent>? _federationEvents;

  /// Initializes the view model.
  Future<bool> init(BuildContext context) async {
    _context = context;
    locales = AppLocalizations.of(_context)!;
    if (_selectedRoute.isEmpty) {
      _selectedRoute = routes.first;
    }
    if (_federationEvents == null) {
      var federationEvents = FederationEventService.getInstance();
      _federationEvents = federationEvents.events.listen(_onFederationEvent);
      federationEvents.connect();
      StorageService.getInstance().start();
      ClientStatusService.getInstance().connect();
      StatisticsService.getInstance().status.addListener(_onStatisticsChanged);
      StatisticsService.getInstance().refresh();
      AiService.getInstance().status.addListener(_onAiChanged);
      AiService.getInstance().refresh();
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
    ClientStatusService.getInstance().close();
    StatisticsService.getInstance().status.removeListener(_onStatisticsChanged);
    AiService.getInstance().status.removeListener(_onAiChanged);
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
  StatisticsStatus? get statistics =>
      StatisticsService.getInstance().status.value;

  /// Whether the AI page is shown, which it is only while the AI processing
  /// is enabled.
  bool get isAiShown => AiService.getInstance().status.value?.enabled ?? false;

  /// Routes of the navigation. The statistics are left out, if the server does
  /// not support them, the AI page, if the AI processing is not enabled.
  List<String> get routes => [
    for (var route in _routerService.nestedRoutes.keys)
      if ((route != StatisticsViewModel.route ||
              StatisticsService.getInstance().status.value != null) &&
          (route != AiViewModel.route || isAiShown))
        route,
  ];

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
    var status = StatisticsService.getInstance().status.value;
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
