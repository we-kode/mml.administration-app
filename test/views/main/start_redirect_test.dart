import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/admin_app.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:mml_admin/view_models/account/login.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/views/account/change_password.dart';
import 'package:mml_admin/views/account/login.dart';
import 'package:mml_admin/views/main/main.dart';

class _PushObserver extends NavigatorObserver {
  final List<String?> routes = [];

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      routes.add(newRoute?.settings.name);
}

void main() {
  late _PushObserver observer;

  Widget app() => MaterialApp(
    navigatorKey: RouterService.getInstance().navigatorKey,
    navigatorObservers: [observer],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Text('login'),
    routes: {
      ChangePasswordViewModel.route: (_) => const ChangePasswordScreen(),
      '/main': (_) => const Text('main'),
    },
    onGenerateRoute: (settings) => MaterialPageRoute(
      settings: settings,
      builder: (_) => const Text('main'),
    ),
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    observer = _PushObserver();
    MainViewModel.route = '/main';
  });

  tearDown(() {
    MainViewModel.route = '/';
    PermissionService.getInstance().clear();
  });

  final user = User(id: 1, name: 'admin', isConfirmed: true);

  testWidgets('an unconfirmed admin gets the password form after the login', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    LoginViewModel().afterLogin(User(id: 2, name: 'new', isConfirmed: false));
    await tester.pumpAndSettle();

    expect(observer.routes, [ChangePasswordViewModel.route]);
    expect(find.byType(Form), findsOneWidget);
  });

  testWidgets('the app starts with the login and no main view below it', (
    tester,
  ) async {
    MainViewModel.route = '/';
    await tester.pumpWidget(const AdminApp());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(MainScreen, skipOffstage: false), findsNothing);

    // Lets the started requests end.
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('a confirmed admin goes to the main view once, without the '
      'password form', (tester) async {
    await tester.pumpWidget(app());
    final vm = LoginViewModel();
    vm.afterLogin(user);
    vm.afterLogin(user);
    await tester.pumpAndSettle();

    expect(observer.routes, ['/main']);
    expect(find.byType(ChangePasswordScreen), findsNothing);
  });

  testWidgets('starting the main view does not rebuild listeners', (
    tester,
  ) async {
    final service = PermissionService.getInstance();
    service.permissions.value = const AdminPermissions(
      permissions: [Permissions.recordsView],
    );
    final vm = MainViewModel();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Row(
          children: [
            ValueListenableBuilder(
              valueListenable: service.permissions,
              builder: (_, _, _) => const SizedBox.shrink(),
            ),
            Builder(
              builder: (context) {
                vm.init(context).ignore();
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(service.can([Permissions.recordsView]), isFalse);

    // Lets the started request end, which is ignored after the disposal.
    vm.dispose();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  });
}
