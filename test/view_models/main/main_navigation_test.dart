import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/ai/ai_section.dart';
import 'package:mml_admin/types/common/navigation_area.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PermissionService permissions;

  setUp(() => permissions = PermissionService.getInstance()..clear());

  test('every page except the settings belongs to exactly one area', () {
    var pages = [for (var routes in MainViewModel.areaRoutes.values) ...routes];

    expect(pages.toSet().length, pages.length);
    expect(
      RouterService.getInstance().nestedRoutes.keys.toSet().difference(
        pages.toSet(),
      ),
      {SettingsViewModel.route},
    );
  });

  test('areas and their pages follow the permissions', () {
    var vm = MainViewModel();
    expect(vm.areas, isEmpty);

    permissions.permissions.value = const AdminPermissions(
      permissions: [Permissions.recordsView, Permissions.rolesView],
    );

    expect(vm.areas, [NavigationArea.library, NavigationArea.administration]);
    expect(vm.areaPages(NavigationArea.library), [RecordsViewModel.route]);
    expect(vm.areaPages(NavigationArea.administration), [
      RolesOverviewViewModel.route,
    ]);
  });

  test('selecting a page shows it in its area', () {
    permissions.permissions.value = AdminPermissions.all;
    var vm = MainViewModel();

    vm.select(RolesOverviewViewModel.route);
    expect(vm.selectedRoute, RolesOverviewViewModel.route);
    expect(vm.selectedArea, NavigationArea.administration);

    vm.openSettings();
    expect(vm.selectedRoute, SettingsViewModel.route);
    expect(vm.selectedArea, isNull);
  });

  test('stays on the page, while its changes are kept', () async {
    permissions.permissions.value = AdminPermissions.all;
    AiViewModel.selectedSection.value = AiSection.genres;
    ClientsViewModel.registerRequested.value = false;
    var vm = MainViewModel();
    await vm.select(AiViewModel.route);
    var asked = 0;
    var leaves = false;
    vm.confirmLeave = () async {
      asked++;
      return leaves;
    };

    expect(await vm.select(RecordsViewModel.route), isFalse);
    await vm.selectArea(NavigationArea.administration);
    await vm.openSettings();
    await vm.openRegistration();
    await vm.select(AiViewModel.route, section: AiSection.templates);
    expect(asked, 5);
    expect(vm.selectedRoute, AiViewModel.route);
    expect(AiViewModel.selectedSection.value, AiSection.genres);
    expect(ClientsViewModel.registerRequested.value, isFalse);

    // The shown page is not left.
    expect(
      await vm.select(AiViewModel.route, section: AiSection.genres),
      isTrue,
    );
    expect(asked, 5);

    leaves = true;
    expect(await vm.select(RecordsViewModel.route), isTrue);
    expect(vm.selectedRoute, RecordsViewModel.route);
  });

  test(
    'the registration shortcut opens the clients with the registration',
    () async {
      ClientsViewModel.registerRequested.value = false;
      permissions.permissions.value = const AdminPermissions(
        permissions: [Permissions.clientsView],
      );
      var vm = MainViewModel();

      await vm.openRegistration();
      expect(ClientsViewModel.registerRequested.value, isFalse);

      permissions.permissions.value = const AdminPermissions(
        permissions: [Permissions.clientsView, Permissions.clientsRegister],
      );
      await vm.openRegistration();
      expect(vm.selectedRoute, ClientsViewModel.route);
      expect(ClientsViewModel.registerRequested.value, isTrue);
      ClientsViewModel.registerRequested.value = false;
    },
  );

  test('selecting a section chooses it on the AI and sync pages', () {
    permissions.permissions.value = AdminPermissions.all;
    var vm = MainViewModel();

    vm.select(AiViewModel.route, section: AiSection.templates);
    expect(vm.selectedRoute, AiViewModel.route);
    expect(AiViewModel.selectedSection.value, AiSection.templates);

    vm.syncUpdateAvailable.value = true;
    vm.select(SyncOverviewViewModel.route, section: SyncSection.audit);
    expect(SyncOverviewViewModel.selectedSection.value, SyncSection.audit);
    expect(vm.syncUpdateAvailable.value, isFalse);
  });

  test('the AI page shows the first allowed section instead of a '
      'forbidden one', () {
    AiViewModel.selectedSection.value = AiSection.genres;
    permissions.permissions.value = const AdminPermissions(
      permissions: [Permissions.aiJobsView],
    );

    var vm = AiViewModel();

    expect(vm.section.value, AiSection.jobs);
  });
}
