import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/l10n/admin_app_localizations_en.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/users/user.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:mml_admin/view_models/main/main.dart';

class _Service implements UserService {
  int requests = 0;
  Object? answer;

  @override
  Future<void> updateUser(User user) async {
    requests++;
    if (answer != null) {
      var options = RequestOptions();
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: HttpStatus.badRequest,
          data: answer,
        ),
      );
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final locales = AppLocalizationsEn();
  late _Service service;
  late ChangePasswordViewModel vm;

  setUp(() {
    service = _Service();
    vm = ChangePasswordViewModel(service: service);
    MainViewModel.route = '/main';
  });

  tearDown(() => MainViewModel.route = '/');

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute(
            settings: RouteSettings(
              arguments: ChangePasswordArguments(User(name: 'admin')),
            ),
            builder: (context) => Scaffold(
              body: FutureBuilder(
                future: vm.init(context),
                builder: (context, state) => state.hasData
                    ? Form(
                        key: vm.formKey,
                        child: Column(
                          children: [
                            TextFormField(validator: vm.validateActualPassword),
                            TextFormField(validator: vm.validateNewPassword),
                          ],
                        ),
                      )
                    : const SizedBox(),
              ),
            ),
          ),
        ],
        onGenerateRoute: (_) =>
            MaterialPageRoute(builder: (_) => const Text('main')),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), 'secret654321');
    }
    vm.actualPassword = 'secret123456';
    vm.newPassword = vm.newConfirmPassword = 'secret654321';
  }

  testWidgets('opens the main view after the change', (tester) async {
    await show(tester);

    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(find.text('main'), findsOneWidget);
  });

  testWidgets('shows the errors of the server in the fields until the form is '
      'sent again', (tester) async {
    await show(tester);
    service.answer = {
      'errors': {
        'OldPassword': ['too short'],
        'NewPassword': ['too simple'],
      },
    };

    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(find.text('too short'), findsOneWidget);
    expect(find.text('too simple'), findsOneWidget);

    service.answer = null;
    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(service.requests, 2);
    expect(find.text('main'), findsOneWidget);
  });

  testWidgets('tells, that the current password is wrong', (tester) async {
    await show(tester);
    service.answer = 'USER_UPDATE_FAILED';

    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(find.text(locales.updatePasswordFailed), findsOneWidget);
    expect(find.text('main'), findsNothing);
  });

  testWidgets('a one-time password must not be kept', (tester) async {
    await show(tester);
    vm.actualPassword = 'secret654321';

    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(service.requests, 0);
    expect(find.text(locales.passwordNotChanged), findsOneWidget);
  });

  testWidgets('sends nothing, if the new passwords differ', (tester) async {
    await show(tester);
    vm.newConfirmPassword = 'other';

    vm.confirmPassword();
    await tester.pumpAndSettle();

    expect(service.requests, 0);
    expect(find.text(locales.invalidConfirmPasswords), findsOneWidget);
  });
}
