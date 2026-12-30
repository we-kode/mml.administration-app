import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/views/library/library.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/views/ai/ai.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/view_models/account/login.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/users/overview.dart';
import 'package:mml_admin/views/announcements/overview.dart';
import 'package:mml_admin/views/account/change_password.dart';
import 'package:mml_admin/views/clients/overview.dart';
import 'package:mml_admin/views/groups/overview.dart';
import 'package:mml_admin/views/livestreams/overview.dart';
import 'package:mml_admin/views/account/login.dart';
import 'package:mml_admin/views/main/main.dart';
import 'package:mml_admin/views/records/overview.dart';
import 'package:mml_admin/views/roles/overview.dart';
import 'package:mml_admin/views/settings/settings.dart';
import 'package:mml_admin/views/share/overview.dart';
import 'package:mml_admin/views/statistics/statistics.dart';
import 'package:mml_admin/views/federation/overview.dart';
import 'package:mml_admin/views/upload/upload.dart';
import 'package:mml_admin/views/users/overview.dart';

/// Service that holds all routing information of the navigators of the app.
class RouterService {
  /// Instance of the router service.
  static final RouterService _instance = RouterService._();

  /// GlobalKey of the state of the main navigator.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  /// Private constructor of the service.
  RouterService._();

  /// Returns the singleton instance of the [RouterService].
  static RouterService getInstance() {
    return _instance;
  }

  /// Routes of the main navigator.
  Map<String, Widget Function(BuildContext)> get routes {
    return {
      LoginViewModel.route: (context) => const LoginScreen(),
      ChangePasswordViewModel.route: (context) => const ChangePasswordScreen(),
      MainViewModel.route: (context) => const MainScreen(),
    };
  }

  /// Name of the initial route for the main navigation.
  String get initialRoute {
    return LoginViewModel.route;
  }

  /// Routes of the nested navigator.
  Map<String, Route<dynamic>?> get nestedRoutes {
    return {
      RecordsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => const RecordsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      UploadViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => const UploadScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      LiveStreamsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const LiveStreamsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      ClientsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => const ClientsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      GroupsOverviewViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const GroupsOverviewScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      UsersOverviewViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const UsersOverviewScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      RolesOverviewViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const RolesOverviewScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      SyncOverviewViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const SyncOverviewScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      ShareRulesViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const ShareRulesScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      AnnouncementsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const AnnouncementsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      LibraryViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => const LibraryScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      AiViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => const AiScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      StatisticsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const StatisticsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
      SettingsViewModel.route: PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) =>
            const SettingsScreen(),
        transitionDuration: const Duration(seconds: 0),
      ),
    };
  }

  /// Permissions of which at least one is needed to show a page. Pages not
  /// listed are shown to every admin.
  final Map<String, List<String>> routePermissions = {
    RecordsViewModel.route: [Permissions.recordsView],
    UploadViewModel.route: [Permissions.recordsUpload],
    LiveStreamsViewModel.route: [Permissions.livestreamsView],
    ClientsViewModel.route: [Permissions.clientsView],
    GroupsOverviewViewModel.route: [Permissions.groupsView],
    UsersOverviewViewModel.route: [Permissions.adminsView],
    RolesOverviewViewModel.route: [Permissions.rolesView],
    SyncOverviewViewModel.route: [
      Permissions.federationPeersView,
      Permissions.federationInvitationsView,
      Permissions.federationRulesView,
      Permissions.federationAuditView,
    ],
    ShareRulesViewModel.route: [Permissions.shareRulesView],
    AnnouncementsViewModel.route: [Permissions.announcementsView],
    LibraryViewModel.route: [
      for (var section in LibrarySection.values) section.view,
    ],
    AiViewModel.route: [
      Permissions.aiJobsView,
      Permissions.aiTemplatesView,
      Permissions.aiGenresView,
    ],
    StatisticsViewModel.route: [Permissions.statisticsView],
  };
}
