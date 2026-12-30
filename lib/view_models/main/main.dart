import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/services/player/record_player.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/clients/client_status.dart';
import 'package:mml_admin/services/federation/federation_events.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/admin_settings.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:mml_admin/types/ai/ai_section.dart';
import 'package:mml_admin/types/common/navigation_area.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/services/upload/tagging.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/users/overview.dart';

/// View model for the main screen.
class MainViewModel extends ChangeNotifier with DisposableNotifier {
  /// Route of the main screen.
  static String route = '/';

  final AiService _aiService = AiService.getInstance();
  final ClientStatusService _clientStatusService =
      ClientStatusService.getInstance();
  final FederationEventService _federationEventService =
      FederationEventService.getInstance();
  final LibraryService _libraryService = LibraryService.getInstance();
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

  /// Locales of the app.
  late AppLocalizations locales;

  /// [RouterService].
  final RouterService _routerService = RouterService.getInstance();

  final AppearanceService _appearance = AppearanceService.getInstance();

  /// Notifies about changes of the appearance of the app.
  Listenable get appearanceChanges => _appearance;

  /// The chosen theme mode.
  ThemeMode get themeMode => _appearance.themeMode;

  /// Changes the theme mode to [mode].
  Future<void> setThemeMode(ThemeMode mode) => _appearance.setThemeMode(mode);

  /// Returns the page of the [settings] for the navigator of the pages.
  Route<dynamic>? pageRoute(RouteSettings settings) =>
      _routerService.nestedRoutes[settings.name];

  /// Asks before the shown page or its form is left. Returns whether it is
  /// left.
  Future<bool> Function()? confirmLeave;

  /// The currently selected route of the navigation.
  String _selectedRoute = '';

  /// Key of the navigator, which shows the pages.
  final GlobalKey<NavigatorState> pageNavigatorKey = GlobalKey();

  /// Pages of each main area of the navigation in the order they are shown.
  static final Map<NavigationArea, List<String>> areaRoutes = {
    NavigationArea.library: [
      RecordsViewModel.route,
      UploadViewModel.route,
      LiveStreamsViewModel.route,
      ShareRulesViewModel.route,
      LibraryViewModel.route,
      AiViewModel.route,
    ],
    NavigationArea.listeners: [
      ClientsViewModel.route,
      GroupsOverviewViewModel.route,
      AnnouncementsViewModel.route,
    ],
    NavigationArea.administration: [
      UsersOverviewViewModel.route,
      RolesOverviewViewModel.route,
    ],
    NavigationArea.operations: [
      StatisticsViewModel.route,
      SyncOverviewViewModel.route,
    ],
  };

  /// Name of the signed in admin or null, if it could not be loaded.
  String? userName;

  /// The signed in admin, if loaded.
  User? user;

  /// Name of the server the admin is signed in to.
  String? serverName;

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
    locales = AppLocalizations.of(context)!;
    await (_started ??= _start());
    return true;
  }

  Future<void> _start() async {
    AdminSettingsService.getInstance();
    // Those of an admin signed in before must not remain, if loading fails.
    // Widgets are being built now, so the listeners are notified afterwards.
    await Future.microtask(_permissions.clear);
    await _permissions.load();
    if (disposed) {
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
    _libraryService.supported.addListener(_onLibraryChanged);
    _libraryService.refresh();
    UploadFormatsService.getInstance().refresh();
    BackupService.getInstance().start();
    _loadProfile();
  }

  /// Loads the name of the admin and the server for the profile menu. The
  /// menu shows what could be loaded.
  Future<void> _loadProfile() async {
    serverName = await SecureStorageService.getInstance().get(
      StorageKey.serverName,
    );
    try {
      user = await AuthService.getInstance().getUserInfo();
      userName = user?.name;
    } catch (_) {
      // The menu works without the name.
    }

    notifyListeners();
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

  @override
  void dispose() {
    _federationEvents?.cancel();
    _federationEventService.close();
    _storageService.stop();
    BackupService.getInstance().stop();
    _clientStatusService.close();
    _statisticsService.status.removeListener(_onStatisticsChanged);
    _aiService.status.removeListener(_onAiChanged);
    _libraryService.supported.removeListener(_onLibraryChanged);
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

    if (route == LibraryViewModel.route && !_libraryService.supported.value) {
      return false;
    }

    if (route == RolesOverviewViewModel.route && !_permissions.rolesSupported) {
      return false;
    }

    var required = _routerService.routePermissions[route];
    return required == null || _permissions.can(required);
  }

  /// The route of the shown page.
  String get selectedRoute => _selectedRoute;

  /// Main areas with at least one page the admin may see.
  List<NavigationArea> get areas {
    var shown = routes;
    return [
      for (var area in NavigationArea.values)
        if (areaRoutes[area]!.any(shown.contains)) area,
    ];
  }

  /// Pages of the [area] the admin may see.
  List<String> areaPages(NavigationArea area) {
    var shown = routes;
    return [
      for (var route in areaRoutes[area]!)
        if (shown.contains(route)) route,
    ];
  }

  /// The area of the shown page or null, if the page belongs to no area.
  NavigationArea? get selectedArea {
    for (var entry in areaRoutes.entries) {
      if (entry.value.contains(_selectedRoute)) {
        return entry.key;
      }
    }

    return null;
  }

  /// Whether the page of the [route] can be opened. The statistics cannot,
  /// while they are disabled.
  bool isEnabled(String route) =>
      route != StatisticsViewModel.route || (statistics?.enabled ?? false);

  /// Shows the page of the [route]. The [section] chooses the section of the
  /// AI or sync page. Returns false and stays on the page, if the admin keeps
  /// the unsaved changes of the shown form.
  Future<bool> select(String route, {Enum? section}) async {
    var stays =
        route == _selectedRoute &&
        (section == null ||
            section == AiViewModel.selectedSection.value ||
            section == LibraryViewModel.selectedSection.value ||
            section == SyncOverviewViewModel.selectedSection.value);
    if (!stays && confirmLeave != null && !await confirmLeave!()) {
      return false;
    }

    _show(route, section: section);
    return true;
  }

  void _show(String route, {Enum? section}) {
    if (section is AiSection) {
      AiViewModel.selectedSection.value = section;
    } else if (section is LibrarySection) {
      LibraryViewModel.selectedSection.value = section;
    } else if (section is SyncSection) {
      SyncOverviewViewModel.selectedSection.value = section;
    }

    if (route == SyncOverviewViewModel.route) {
      syncUpdateAvailable.value = false;
    }

    if (route == _selectedRoute) {
      notifyListeners();
      return;
    }

    _selectedRoute = route;
    notifyListeners();
    loadPage();
  }

  /// Shows the first page of the [area], which can be opened.
  Future<void> selectArea(NavigationArea area) async {
    var route = areaPages(area).where(isEnabled).firstOrNull;
    if (route != null) {
      await select(route);
    }
  }

  /// Shows the settings.
  Future<void> openSettings() => select(SettingsViewModel.route);

  /// Shows the clients and opens the registration of a device, if the admin
  /// may register devices.
  Future<void> openRegistration() async {
    if (!routes.contains(ClientsViewModel.route) ||
        !_permissions.can([Permissions.clientsRegister])) {
      return;
    }

    if (await select(ClientsViewModel.route)) {
      ClientsViewModel.registerRequested.value = true;
    }
  }

  /// Leaves the statistics, when they are disabled or not supported anymore,
  /// and updates the navigation.
  void _onStatisticsChanged() {
    var status = _statisticsService.status.value;
    if (_selectedRoute == StatisticsViewModel.route &&
        (status == null || !status.enabled)) {
      _show(routes.first);
      return;
    }

    notifyListeners();
  }

  /// Leaves the AI page, when the AI processing is disabled, and updates the
  /// navigation. The selected page is kept, although its index changes.
  void _onAiChanged() {
    if (_selectedRoute == AiViewModel.route && !isAiShown) {
      _show(routes.first);
      return;
    }

    notifyListeners();
  }

  /// Leaves the catalog, when the server does not support it, and updates the
  /// navigation.
  void _onLibraryChanged() {
    if (_selectedRoute == LibraryViewModel.route &&
        !_libraryService.supported.value) {
      _show(routes.first);
      return;
    }

    notifyListeners();
  }

  /// Leaves the selected page, when the admin lost the permission for it, and
  /// updates the navigation.
  void _onPermissionsChanged() {
    _updateServices();
    _libraryService.refresh();
    UploadFormatsService.getInstance().refresh();
    BackupService.getInstance().refresh();
    if (!routes.contains(_selectedRoute)) {
      _selectedRoute = routes.first;
      notifyListeners();
      loadPage();
      return;
    }

    notifyListeners();
  }

  /// Opens the upload page or null, if the admin cannot open it.
  Future<bool> Function()? get openUpload =>
      routes.contains(UploadViewModel.route)
      ? () => select(UploadViewModel.route)
      : null;

  /// Whether the password of the signed in admin can be changed.
  bool get canChangePassword => user != null;

  /// Opens the form to change the password of the signed in admin.
  Future<void> changePassword() async {
    // The main screen is loaded again after the change.
    if (confirmLeave != null && !await confirmLeave!()) {
      return;
    }

    await _routerService.navigatorKey.currentState!.pushNamed(
      ChangePasswordViewModel.route,
      arguments: ChangePasswordArguments(user!, isManualTriggered: true),
    );
  }

  /// Logouts the user.
  void logout() async {
    if (confirmLeave != null && !await confirmLeave!()) {
      return;
    }

    // The overlay stays until the login replaces the app.
    showProgressIndicator();
    await RecordPlayerService.getInstance().stop();
    UploadService.getInstance()
      ..cancel()
      ..clear();
    TaggingService.getInstance().session.value = null;
    UploadViewModel.showsTagging.value = false;
    await AuthService.getInstance().logout();
  }

  /// Loads the selected page of the navigation.
  void loadPage() {
    RecordPlayerService.getInstance().stop();
    pageNavigatorKey.currentState?.pushReplacementNamed(_selectedRoute);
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
