import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/roles/role.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/roles/edit.dart';
import 'package:mml_admin/views/roles/edit.dart';

/// Api, which answers each request with the response of the [answer].
class _Api extends Fake implements ApiService {
  final Future<Response<dynamic>> Function(String path) answer;

  _Api(this.answer);

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async => await answer(path) as Response<T>;
}

void main() {
  const view = Permissions.recordsView;
  const edit = Permissions.recordsEdit;
  const share = Permissions.shareCreate;

  late Map<String, dynamic> role;
  late RoleEditDialogViewModel vm;

  Future<void> pump(WidgetTester tester) async {
    vm = RoleEditDialogViewModel(
      service: RoleService.test(
        _Api((path) async {
          return Response(
            requestOptions: RequestOptions(),
            data: path.endsWith('catalog')
                ? [
                    {'key': view, 'requires': <String>[]},
                    {
                      'key': edit,
                      'requires': [view],
                    },
                    {
                      'key': share,
                      'requires': [view],
                    },
                  ]
                : role,
          );
        }),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: RoleEditDialog(roleId: 1, viewModel: vm)),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: [Permissions.fullAccess],
      isSuperadmin: true,
    );
    role = {'id': 1, 'name': 'Editor', 'permissions': <String>[]};
  });

  testWidgets('grants required permissions and removes dependent ones', (
    tester,
  ) async {
    await pump(tester);
    vm.setPermission(edit, true);
    expect(vm.role.permissions, unorderedEquals([view, edit]));
    expect(vm.areaState('records'), isTrue);

    vm.setPermission(share, true);
    vm.setPermission(view, false);
    expect(vm.role.permissions, isEmpty);

    vm.setArea('share', true);
    expect(vm.role.permissions, unorderedEquals([view, share]));
    expect(vm.areaState('records'), isNull);
  });

  testWidgets('shows permissions and their requirements of other areas', (
    tester,
  ) async {
    await pump(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Records'));
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Requires: Records – View'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(vm.role.permissions, unorderedEquals([view, edit]));
  });

  testWidgets('only superadmins grant or change full access', (tester) async {
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: [Permissions.rolesView, Permissions.rolesEdit],
    );
    WkdSwitchTile fullAccess() => tester.widget(find.byType(WkdSwitchTile));

    await pump(tester);
    expect(vm.isEditable, isTrue);
    expect(fullAccess().onChanged, isNull);

    await tester.pumpWidget(const SizedBox());
    role['permissions'] = [Permissions.fullAccess];
    await pump(tester);
    expect(vm.isEditable, isFalse);
  });

  testWidgets('limits the name to the length of the server', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextFormField), 'a' * 300);
    expect(vm.role.name, 'a' * 256);
  });

  testWidgets('the superadmin role is read-only', (tester) async {
    role = {
      'id': 1,
      'name': 'Superadmin',
      'permissions': [Permissions.fullAccess],
      'isProtected': true,
    };
    await pump(tester);

    expect(vm.isEditable, isFalse);
    expect(find.text('Save'), findsNothing);
    expect(
      tester.widget<WkdSwitchTile>(find.byType(WkdSwitchTile)).onChanged,
      isNull,
    );
  });
}
