import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/side_pane_layout.dart';
import 'package:mml_admin/views/main/main_header.dart';
import 'package:mml_admin/views/main/main_rail.dart';
import 'package:mml_admin/views/main/main_sub_navigation.dart';
import 'package:mml_admin/view_models/settings/app_update.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/views/records/upload.dart';
import 'package:mml_admin/views/upload/tagging.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';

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
            Consumer<MainViewModel>(
              builder: (context, vm, _) => MainRail(vm: vm),
            ),
            Consumer2<MainViewModel, PageHeaderViewModel>(
              builder: (context, vm, header, _) =>
                  header.navigation ?? MainSubNavigation(vm: vm),
            ),
            Expanded(
              child: Column(
                children: [
                  Consumer<MainViewModel>(
                    builder: (context, vm, _) => MainHeader(vm: vm),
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
            onGenerateRoute: vm.pageRoute,
          ),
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
}
