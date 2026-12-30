import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/users/overview.dart';

void main() {
  final superadmin = Role(
    id: 1,
    name: 'Superadmin',
    permissions: [Permissions.fullAccess],
    isProtected: true,
  );
  final editor = Role(id: 2, name: 'Editor');
  late UsersOverviewViewModel vm;

  void signIn({required bool isSuperadmin}) =>
      PermissionService.getInstance().permissions.value = AdminPermissions(
        permissions: const [
          Permissions.adminsView,
          Permissions.adminsAssignRoles,
        ],
        isSuperadmin: isSuperadmin,
      );

  // The list of admins only refers to the roles by id and name.
  User user(int id, List<Role> roles) => User(
    id: id,
    name: 'Admin $id',
    roles: [for (var role in roles) Role(id: role.id, name: role.name)],
  );

  setUp(() {
    vm = UsersOverviewViewModel()
      ..ownId = 1
      ..roles = ModelList([superadmin, editor], 0, 2);
  });

  tearDown(PermissionService.getInstance().clear);

  test('own roles and those of superadmins are protected', () {
    signIn(isSuperadmin: false);
    expect(vm.canEditRoles(user(1, [editor])), isFalse);
    expect(vm.canEditRoles(user(2, [superadmin])), isFalse);
    expect(vm.canEditRoles(user(3, [editor])), isTrue);

    signIn(isSuperadmin: true);
    expect(vm.canEditRoles(user(1, [superadmin])), isFalse);
    expect(vm.canEditRoles(user(2, [superadmin])), isTrue);
  });

  testWidgets('a rejected change shows the previous roles again', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    var admin = user(3, [editor]);
    var notified = 0;
    vm.addListener(() => notified++);
    final locales = await AppLocalizations.delegate.load(const Locale('en'));

    // Every request fails in tests.
    await tester.runAsync(() => vm.rolesChanged(admin, [], locales));

    expect(admin.roles, [editor]);
    expect(notified, 1);
  });

  testWidgets('roles are only editable after switching and if allowed', (
    tester,
  ) async {
    var changes = <(ModelBase, List<String>)>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          deleteItems: null,
          editItem: null,
          availableTags: vm.roles,
          canEditTags: (item) => (item as User).id != 1,
          onChangedAvailableTags: (item, tags) async => changes.add((
            item,
            [for (var tag in tags) tag.getDisplayDescription()],
          )),
          enableFastActionSwitch: true,
          loadData: ({filter, offset, take, subfilter}) async => ModelList(
            [
              user(1, [superadmin]),
              user(2, []),
            ],
            0,
            2,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Every row shows all roles, the assigned ones marked.
    expect(find.text('Superadmin'), findsNWidgets(2));
    expect(find.text('Editor'), findsNWidgets(2));
    // Roles, which are not assigned, show their own icon.
    expect(find.byIcon(Symbols.admin_panel_settings), findsOneWidget);
    expect(find.byIcon(Symbols.shield_person), findsNWidgets(2));

    await tester.tap(find.text('Editor').last);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);

    await tester.tap(find.byIcon(Symbols.edit));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editor').first);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);

    await tester.tap(find.text('Editor').last);
    await tester.pumpAndSettle();
    expect(changes.single.$1.getIdentifier(), 2);
    expect(changes.single.$2, ['Editor']);
  });
}
