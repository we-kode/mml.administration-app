import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/dialogs/app_update_dialog.dart';
import 'package:mml_admin/components/common/profile_button.dart';
import 'package:mml_admin/components/forms/side_pane_layout.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/upload/upload_indicator.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/services/appearance.dart';
import 'package:mml_admin/types/app_update_status.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:mml_admin/components/common/sub_navigation.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/ai_section.dart';
import 'package:mml_admin/types/navigation_area.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/view_models/app_update.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/view_models/main.dart';
import 'package:mml_admin/extensions/library_labels.dart';
import 'package:mml_admin/types/library_section.dart';
import 'package:mml_admin/view_models/library/library.dart';
import 'package:mml_admin/view_models/page_header.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/side_pane.dart';
import 'package:mml_admin/view_models/share_rules/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/upload.dart';
import 'package:mml_admin/views/upload/tagging.dart';
import 'package:mml_admin/view_models/sync/overview.dart';
import 'package:mml_admin/view_models/users/overview.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/models/shortcut_keys.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Main view with the navigation of the main areas, the pages of the selected
/// area, the page header with the profile menu and the nested navigator.
class MainScreen extends StatelessWidget {
  /// Initializes the instance.
  const MainScreen({super.key});

  /// Builds the main screen with the navigator instance.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppUpdateViewModel>(
      create: (context) =>
          AppUpdateViewModel(SettingsViewModel.version)..check(),
      child: _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      body: ChangeNotifierProvider<MainViewModel>(
        create: (context) => MainViewModel(),
        builder: (context, _) {
          var vm = Provider.of<MainViewModel>(context, listen: false);

          return AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return MultiProvider(
                providers: [
                  ChangeNotifierProvider<PageHeaderViewModel>(
                    create: (context) => PageHeaderViewModel(),
                  ),
                  ChangeNotifierProvider<SidePaneController>(
                    create: (context) => SidePaneController(),
                  ),
                ],
                builder: (context, _) => _shell(context, vm),
              );
            },
          );
        },
      ),
    );
  }

  /// Returns the navigation, the page header and the pages with the
  /// shortcuts to search and to open the settings.
  Widget _shell(BuildContext context, MainViewModel vm) {
    var header = Provider.of<PageHeaderViewModel>(context, listen: false);
    var pane = Provider.of<SidePaneController>(context, listen: false);
    vm.confirmLeave = () => pane.leave(context);
    return CallbackShortcuts(
      bindings: {
        ShortcutKeys.activator(LogicalKeyboardKey.keyS, alt: true):
            vm.openSettings,
        ShortcutKeys.activator(LogicalKeyboardKey.keyF):
            header.searchFocus.requestFocus,
        ShortcutKeys.activator(LogicalKeyboardKey.keyR, alt: true):
            vm.openRegistration,
        ShortcutKeys.activator(LogicalKeyboardKey.keyU, alt: true): () =>
            _upload(vm, RecordsViewModel.pickFiles),
        ShortcutKeys.activator(LogicalKeyboardKey.keyD, alt: true): () =>
            _upload(vm, RecordsViewModel.pickFolder),
        ShortcutKeys.activator(LogicalKeyboardKey.keyA, alt: true): () =>
            TaggingScreen.open(vm),
        for (var (index, key) in _areaKeys.indexed)
          SingleActivator(key, alt: true): () {
            var areas = vm.areas;
            if (index < areas.length) {
              vm.selectArea(areas[index]);
            }
          },
      },
      child: Focus(
        autofocus: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer<MainViewModel>(builder: (context, vm, _) => _rail(vm)),
            Consumer2<MainViewModel, PageHeaderViewModel>(
              builder: (context, vm, header, _) =>
                  header.navigation ?? _subNavigation(context, vm),
            ),
            Expanded(
              child: Column(
                children: [
                  Consumer<MainViewModel>(
                    builder: (context, vm, _) => _header(context, vm),
                  ),
                  Expanded(child: _pages(context, vm)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows the upload page and uploads, what the admin picks with [pick],
  /// if the admin may upload.
  void _upload(
    MainViewModel vm,
    Future<List<String>> Function(AppLocalizations) pick,
  ) async {
    final open = vm.openUpload;
    if (open == null || !await open()) {
      return;
    }

    RecordUploadDialog.pickAndShow(pick(vm.locales));
  }

  /// Returns the action, which shows the queue of the uploads instead of the
  /// tagging session, or null, if the admin cannot open it.
  Future<bool> Function()? _openQueue(MainViewModel vm) {
    final open = vm.openUpload;
    if (open == null) {
      return null;
    }

    return () async {
      if (!(await vm.confirmLeave?.call() ?? true) || !await open()) {
        return false;
      }

      UploadViewModel.showsTagging.value = false;
      return true;
    };
  }

  /// Returns the pages next to the side pane, which is closed when another
  /// page is shown.
  Widget _pages(BuildContext context, MainViewModel vm) {
    var pane = Provider.of<SidePaneController>(context, listen: false);
    var route = vm.selectedRoute;
    return SidePaneLayout(
      controller: pane,
      page: Consumer<MainViewModel>(
        builder: (context, vm, child) {
          if (vm.selectedRoute != route) {
            route = vm.selectedRoute;
            WidgetsBinding.instance.addPostFrameCallback((_) => pane.close());
          }
          return child!;
        },
        // Keeps the route barriers from hiding the navigation and the
        // header from screen readers.
        child: Semantics(
          container: true,
          child: Navigator(
            key: vm.pageNavigatorKey,
            initialRoute: vm.routes.first,
            onGenerateRoute: (settings) {
              return RouterService.getInstance().nestedRoutes[settings.name];
            },
          ),
        ),
      ),
    );
  }

  /// Returns the rail with the main areas the admin may see.
  Widget _rail(MainViewModel vm) {
    var areas = vm.areas;
    if (areas.isEmpty) {
      return const SizedBox.shrink();
    }

    var selected = vm.selectedArea;
    return NavigationRail(
      selectedIndex: selected == null ? null : areas.indexOf(selected),
      onDestinationSelected: (index) {
        if (areas[index] != selected) {
          vm.selectArea(areas[index]);
        }
      },
      leading: Padding(
        padding: const EdgeInsets.only(bottom: WkdSpace.s3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(WkdShape.medium),
          child: Assets.images.logo.image(
            width: WkdSize.control,
            height: WkdSize.control,
          ),
        ),
      ),
      destinations: [
        for (var area in areas)
          NavigationRailDestination(
            icon: _areaIcon(vm, area, false),
            selectedIcon: _areaIcon(vm, area, true),
            label: Text(_areaLabel(vm, area)),
          ),
      ],
    );
  }

  /// Returns the icon of the [area], which shows a badge on the operations,
  /// while new sync entries are available.
  Widget _areaIcon(MainViewModel vm, NavigationArea area, bool selected) {
    var icon = Icon(switch (area) {
      NavigationArea.library => Symbols.library_music,
      NavigationArea.listeners => Symbols.headphones,
      NavigationArea.administration => Symbols.admin_panel_settings,
      NavigationArea.operations => Symbols.dns,
    }, fill: selected ? 1 : 0);
    if (area != NavigationArea.operations) {
      return icon;
    }

    return ValueListenableBuilder<bool>(
      valueListenable: vm.syncUpdateAvailable,
      builder: (context, available, child) =>
          Badge(isLabelVisible: available, smallSize: WkdSpace.s2, child: icon),
    );
  }

  String _areaLabel(MainViewModel vm, NavigationArea area) => switch (area) {
    NavigationArea.library => vm.locales.navLibrary,
    NavigationArea.listeners => vm.locales.navListeners,
    NavigationArea.administration => vm.locales.navAdministration,
    NavigationArea.operations => vm.locales.navOperations,
  };

  /// Returns the pages of the selected area as navigation drawer. The
  /// sections of the AI and sync pages are listed as pages of their own below
  /// the name of the page.
  Widget _subNavigation(BuildContext context, MainViewModel vm) {
    var area = vm.selectedArea;
    if (area == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        AiViewModel.selectedSection,
        LibraryViewModel.selectedSection,
        SyncOverviewViewModel.selectedSection,
        vm.syncUpdateAvailable,
      ]),
      builder: (context, _) {
        var children = <Widget>[
          SubNavigation.title(context, _areaLabel(vm, area)),
        ];
        var actions = <VoidCallback>[];
        int? selected;
        void add(
          String label,
          IconData icon,
          bool isSelected,
          VoidCallback? onTap, {
          String? disabledInfo,
        }) {
          if (isSelected) {
            selected = actions.length;
          }
          actions.add(onTap ?? () {});
          children.add(
            NavigationDrawerDestination(
              enabled: onTap != null,
              icon: Icon(icon),
              label: SubNavigation.label(label, tooltip: disabledInfo),
            ),
          );
        }

        for (var route in vm.areaPages(area)) {
          if (route == AiViewModel.route) {
            children.add(SubNavigation.title(context, vm.locales.aiNavigation));
            for (var section in AiViewModel.allowedSections) {
              var (label, icon) = _aiInfo(vm, section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    AiViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else if (route == LibraryViewModel.route) {
            children.add(SubNavigation.title(context, vm.locales.catalog));
            for (var section in LibraryViewModel.allowedSections) {
              var (label, icon) = vm.locales.librarySection(section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    LibraryViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else if (route == SyncOverviewViewModel.route) {
            children.add(
              SubNavigation.title(
                context,
                vm.locales.sync,
                badge: vm.syncUpdateAvailable.value,
              ),
            );
            for (var section in SyncOverviewViewModel.allowedSections) {
              var (label, icon) = _syncInfo(vm, section);
              add(
                label,
                icon,
                vm.selectedRoute == route &&
                    SyncOverviewViewModel.selectedSection.value == section,
                () => vm.select(route, section: section),
              );
            }
          } else {
            var (label, icon) = _pageInfo(vm, route);
            var enabled = vm.isEnabled(route);
            add(
              label,
              icon,
              vm.selectedRoute == route,
              enabled ? () => vm.select(route) : null,
              disabledInfo: enabled ? null : vm.locales.statisticsDisabled,
            );
          }
        }

        return SubNavigation(
          selectedIndex: selected,
          onDestinationSelected: (index) => actions[index](),
          children: children,
        );
      },
    );
  }

  (String, IconData) _aiInfo(MainViewModel vm, AiSection section) =>
      switch (section) {
        AiSection.genres => (vm.locales.aiGenres, Symbols.genres),
        AiSection.jobs => (vm.locales.aiJobs, Symbols.pending_actions),
        AiSection.templates => (vm.locales.aiTemplates, Symbols.description),
      };

  (String, IconData) _syncInfo(MainViewModel vm, SyncSection section) =>
      switch (section) {
        SyncSection.invitations => (vm.locales.invitations, Symbols.key),
        SyncSection.peers => (vm.locales.peers, Symbols.hub),
        SyncSection.rules => (vm.locales.rules, Symbols.rule),
        SyncSection.audit => (vm.locales.audit, Symbols.history),
      };

  (String, IconData) _pageInfo(MainViewModel vm, String route) =>
      switch (route) {
        _ when route == UploadViewModel.route => (
          vm.locales.uploadNavigation,
          Symbols.upload,
        ),
        _ when route == LiveStreamsViewModel.route => (
          vm.locales.livestreams,
          Symbols.sensors,
        ),
        _ when route == ClientsViewModel.route => (
          vm.locales.devices,
          Symbols.phone_android_rounded,
        ),
        _ when route == GroupsOverviewViewModel.route => (
          vm.locales.groups,
          Symbols.vibration,
        ),
        _ when route == UsersOverviewViewModel.route => (
          vm.locales.adminUsers,
          Symbols.person,
        ),
        _ when route == RolesOverviewViewModel.route => (
          vm.locales.roles,
          Symbols.groups,
        ),
        _ when route == ShareRulesViewModel.route => (
          vm.locales.share,
          Symbols.share,
        ),
        _ when route == AnnouncementsViewModel.route => (
          vm.locales.announcements,
          Symbols.campaign,
        ),
        _ when route == StatisticsViewModel.route => (
          vm.locales.statistics,
          Symbols.monitoring,
        ),
        _ when route == SettingsViewModel.route => (
          vm.locales.settings,
          Symbols.settings,
        ),
        _ => (vm.locales.records, Symbols.music_note),
      };

  /// Returns the title of the shown page or of its shown section followed by
  /// the [count] of its entries, if known.
  Widget _title(MainViewModel vm, int? count) {
    var route = vm.selectedRoute;
    if (route == AiViewModel.route) {
      return ValueListenableBuilder<AiSection>(
        valueListenable: AiViewModel.selectedSection,
        builder: (context, section, _) =>
            _titleText(context, _aiInfo(vm, section).$1, count),
      );
    }

    if (route == LibraryViewModel.route) {
      return ValueListenableBuilder<LibrarySection>(
        valueListenable: LibraryViewModel.selectedSection,
        builder: (context, section, _) =>
            _titleText(context, vm.locales.librarySection(section).$1, count),
      );
    }

    if (route == SyncOverviewViewModel.route) {
      return ValueListenableBuilder<SyncSection>(
        valueListenable: SyncOverviewViewModel.selectedSection,
        builder: (context, section, _) =>
            _titleText(context, _syncInfo(vm, section).$1, count),
      );
    }

    return Builder(
      builder: (context) => _titleText(context, _pageInfo(vm, route).$1, count),
    );
  }

  Widget _titleText(BuildContext context, String title, int? count) {
    var theme = Theme.of(context);
    var exact = count == null
        ? null
        : MaterialLocalizations.of(context).formatDecimal(count);
    var text = Text.rich(
      TextSpan(
        text: title,
        children: [
          if (count != null)
            TextSpan(
              text: '  ${_shortCount(count) ?? exact}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleLarge,
    );
    return count == null || _shortCount(count) == null
        ? text
        : Tooltip(message: exact, child: text);
  }

  /// Returns large [count]s shortened to thousands or millions, like 12k+,
  /// or null for counts below a thousand.
  static String? _shortCount(int count) => count >= 1000000
      ? '${count ~/ 1000000}M+'
      : count >= 1000
      ? '${count ~/ 1000}k+'
      : null;

  /// Returns the search bar of the page with the shortcut to focus it.
  Widget _search(
    BuildContext context,
    MainViewModel vm,
    PageHeaderViewModel header,
  ) {
    return WkdSearchBar(
      controller: header.search,
      focusNode: header.searchFocus,
      onChanged: header.onSearch,
      shortcut: KeyHint('${ShortcutKeys.primary(vm.locales)} F'),
    );
  }

  /// Returns the header of the page with its title, the number of its
  /// entries, its search and actions, the uploads and the profile menu.
  Widget _header(BuildContext context, MainViewModel vm) {
    var update = context.watch<AppUpdateViewModel>();
    var appearance = AppearanceService.getInstance();
    var updateShown = switch (update.status) {
      AppUpdateStatus.available ||
      AppUpdateStatus.downloading ||
      AppUpdateStatus.downloadFailed => true,
      _ => false,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s6,
        WkdSpace.s2,
        WkdSpace.s3,
        WkdSpace.s2,
      ),
      child: Consumer<PageHeaderViewModel>(
        builder: (context, header, _) => Row(
          spacing: WkdSpace.s2,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _titleWidth),
              child: header.heading != null
                  ? header.heading!
                  : header.title == null
                  ? _title(vm, header.count)
                  : _titleText(context, header.title!, header.count),
            ),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child:
                  header.content ??
                  (header.search == null
                      ? const SizedBox.shrink()
                      : _search(context, vm, header)),
            ),
            ...header.actions,
            UploadIndicator(onOpen: _openQueue(vm)),
            ListenableBuilder(
              listenable: appearance,
              builder: (context, _) => ProfileButton(
                name: vm.userName,
                server: vm.serverName,
                onSettings: vm.openSettings,
                onChangePassword: vm.canChangePassword
                    ? vm.changePassword
                    : null,
                onSessions: () => showSideSheet(
                  context: context,
                  builder: (_) => const SessionsScreen(),
                ),
                themeMode: appearance.themeMode,
                onThemeMode: appearance.setThemeMode,
                update: updateShown
                    ? update.latestVersion ?? update.currentVersion
                    : null,
                onUpdate: () => AppUpdateDialog.show(context, update),
                onLogout: vm.logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Keys, which open the main areas in their order with Alt.
  static const List<LogicalKeyboardKey> _areaKeys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
  ];

  /// Largest width of the page title (20rem).
  static const double _titleWidth = WkdSpace.s4 * 20;
}
