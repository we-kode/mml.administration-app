import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/floating_extended_chip_update.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/view_models/app_update.dart';
import 'package:mml_admin/view_models/main.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/share_rules/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/sync/overview.dart';
import 'package:mml_admin/view_models/users/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:provider/provider.dart';

/// Main view with nested navigation element.
class MainScreen extends StatelessWidget {
  /// Initializes the instance.
  const MainScreen({super.key});

  /// Builds the main screen with the navigator instance.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppUpdateViewModel>(
      create: (context) =>
          AppUpdateViewModel(SettingsViewModel.version)..check(),
      child: Stack(
        children: [
          Positioned.fill(child: _buildScaffold()),
          const Positioned(
            right: 10,
            bottom: 10,
            child: FloatingExtendedChipUpdate(),
          ),
        ],
      ),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      body: ChangeNotifierProvider<MainViewModel>(
        create: (context) => MainViewModel(),
        builder: (context, _) {
          var vm = Provider.of<MainViewModel>(context, listen: false);

          return FutureBuilder(
            future: vm.init(context),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return Row(
                children: [
                  Stack(
                    children: [
                      Consumer<MainViewModel>(
                        builder: (context, vm, _) {
                          return NavigationRail(
                            selectedIndex: vm.selectedIndex,
                            onDestinationSelected: (int index) {
                              if (index == vm.selectedIndex) {
                                return;
                              }
                              vm.selectedIndex = index;
                              vm.loadPage();
                            },
                            labelType: NavigationRailLabelType.all,
                            destinations: [
                              for (var route in vm.routes)
                                _destination(vm, route),
                            ],
                          );
                        },
                      ),
                      Positioned(
                        bottom: 10,
                        right: 0,
                        left: 0,
                        child: IconButton(
                          icon: const Icon(Symbols.logout),
                          onPressed: vm.logout,
                          tooltip: vm.locales.logout,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Navigator(
                      initialRoute: vm.routes.first,
                      onGenerateRoute: (settings) {
                        return RouterService.getInstance().nestedRoutes[settings
                            .name];
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Returns the navigation destination of the page with the given [route].
  NavigationRailDestination _destination(MainViewModel vm, String route) {
    if (route == SyncOverviewViewModel.route) {
      return NavigationRailDestination(
        icon: ValueListenableBuilder<bool>(
          valueListenable: vm.syncUpdateAvailable,
          builder: (context, updatesAvailable, child) {
            return Badge(
              isLabelVisible: updatesAvailable,
              smallSize: 8,
              child: Icon(Symbols.graph_7),
            );
          },
        ),
        label: Text(vm.locales.sync),
      );
    }

    if (route == StatisticsViewModel.route) {
      return _statisticsItem(vm, vm.statistics!.enabled);
    }

    return switch (route) {
      _ when route == LiveStreamsViewModel.route => _navItem(
        Symbols.sensors,
        vm.locales.livestreams,
      ),
      _ when route == ClientsViewModel.route => _navItem(
        Symbols.phone_android_rounded,
        vm.locales.devices,
      ),
      _ when route == GroupsOverviewViewModel.route => _navItem(
        Symbols.vibration,
        vm.locales.groups,
      ),
      _ when route == UsersOverviewViewModel.route => _navItem(
        Symbols.person,
        vm.locales.adminUsers,
      ),
      _ when route == RolesOverviewViewModel.route => _navItem(
        Symbols.groups,
        vm.locales.roles,
      ),
      _ when route == ShareRulesViewModel.route => _navItem(
        Symbols.share,
        vm.locales.share,
      ),
      _ when route == AnnouncementsViewModel.route => _navItem(
        Symbols.campaign,
        vm.locales.announcements,
      ),
      _ when route == AiViewModel.route => _navItem(
        Symbols.auto_awesome,
        vm.locales.aiNavigation,
      ),
      _ when route == SettingsViewModel.route => _navItem(
        Symbols.settings,
        vm.locales.settings,
      ),
      _ => _navItem(Symbols.music_note, vm.locales.records),
    };
  }

  /// Returns the destination of the statistics, which is disabled with a hint,
  /// if the statistics are not [enabled].
  NavigationRailDestination _statisticsItem(MainViewModel vm, bool enabled) {
    var icon = const Icon(Symbols.monitoring);
    return NavigationRailDestination(
      icon: enabled
          ? icon
          : Tooltip(message: vm.locales.statisticsDisabled, child: icon),
      selectedIcon: const Icon(Symbols.monitoring, fill: 1),
      label: Text(vm.locales.statistics),
      disabled: !enabled,
    );
  }

  /// Returns a new navigation rail destination with the given
  /// [label] and [icon].
  NavigationRailDestination _navItem(IconData icon, String label) {
    return NavigationRailDestination(
      icon: Icon(icon),
      selectedIcon: Icon(icon, fill: 1),
      label: Text(label),
    );
  }
}
