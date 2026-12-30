import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/users/user.dart';
import 'package:mml_admin/view_models/users/edit.dart';
import 'package:mml_admin/views/users/edit.dart';

/// Api, which knows one admin and records the paths of the requests.
class _Api extends Fake implements ApiService {
  final Map<String, dynamic> user = {'id': 2, 'name': 'Editor'};
  final List<String> paths = [];

  /// Error code, with which resetting the password is rejected.
  String? rejection;

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    paths.add(path);
    var request = RequestOptions(path: path);
    if (path.endsWith('/resetPassword') && rejection != null) {
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 403,
          data: rejection,
        ),
      );
    }

    return Response<dynamic>(
          requestOptions: request,
          data: path.endsWith('/resetPassword') ? {'password': 'once'} : user,
        )
        as Response<T>;
  }
}

void main() {
  const reset = '/identity/user/2/resetPassword';
  late _Api api;

  Future<void> pump(WidgetTester tester, {int? userId = 2}) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: UsersEditDialog(
            userId: userId,
            viewModel: UsersEditDialogViewModel(service: UserService.test(api)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    api = _Api();
    // without the tab of the roles, which are loaded from the server
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
  });

  tearDown(PermissionService.getInstance().clear);

  testWidgets('shows the one-time password after the confirmation', (
    tester,
  ) async {
    api.user['canResetPassword'] = true;
    await pump(tester);
    expect(find.byType(WkdPasswordField), findsNothing);

    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.paths, isNot(contains(reset)));

    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(api.paths, contains(reset));
    expect(find.text('once'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('once'), findsNothing);
    expect(find.byType(UsersEditDialog), findsOneWidget);
  });

  testWidgets('shows why the server rejected the reset', (tester) async {
    api
      ..user['canResetPassword'] = true
      ..rejection = 'MORE_PERMISSIONS';
    await pump(tester);

    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.textContaining('permissions you lack'), findsOneWidget);
    expect(find.text('One-time password'), findsNothing);
  });

  testWidgets('offers no password without the right to reset it', (
    tester,
  ) async {
    api.user['canResetPassword'] = false;
    await pump(tester);
    expect(find.text('Reset password'), findsNothing);
    expect(find.byType(WkdPasswordField), findsNothing);
  });

  testWidgets('enters the password of new admins and on older servers', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Reset password'), findsNothing);
    expect(find.byType(WkdPasswordField), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, userId: null);
    expect(find.byType(WkdPasswordField), findsOneWidget);
  });
}
