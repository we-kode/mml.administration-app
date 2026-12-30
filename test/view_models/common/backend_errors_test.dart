import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';

class _Form with BackendErrors {}

void main() {
  late _Form vm;
  late GlobalKey<FormState> key;

  Future<void> show(WidgetTester tester) async {
    vm = _Form();
    key = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: TextFormField(
              validator: (value) => vm.withBackendErrors('Name', null),
            ),
          ),
        ),
      ),
    );
  }

  DioException badRequest(Object data) => DioException(
    requestOptions: RequestOptions(),
    response: Response(
      requestOptions: RequestOptions(),
      statusCode: HttpStatus.badRequest,
      data: data,
    ),
  );

  testWidgets('a saved form is done', (tester) async {
    await show(tester);

    expect(await vm.saveForm(key, () async {}), isTrue);
  });

  testWidgets('shows the errors of the fields the server rejected', (
    tester,
  ) async {
    await show(tester);

    var done = await vm.saveForm(
      key,
      () => throw badRequest({
        'errors': {
          'Name': ['taken'],
        },
      }),
    );
    await tester.pump();

    expect(done, isFalse);
    expect(find.text('taken'), findsOneWidget);

    vm.clearBackendErrors('Name');
    expect(vm.withBackendErrors('Name', 'empty'), 'empty');
  });

  testWidgets('passes other errors to the caller', (tester) async {
    await show(tester);
    DioException? error;

    var done = await vm.saveForm(
      key,
      () => throw badRequest('CODE'),
      onError: (e) => error = e,
    );

    expect(done, isFalse);
    expect(error, isNotNull);
  });

  test('joins the errors of the app and the server', () {
    final vm = _Form()
      ..errors = {
        'Name': ['a', 'b'],
      };

    expect(vm.withBackendErrors('Name', 'empty'), 'empty\na\nb');
    expect(vm.withBackendErrors('Other', null), isNull);
  });

  Future<BuildContext> open(WidgetTester tester) async {
    late BuildContext form;
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) {
                    form = context;
                    return const Scaffold(body: Text('form'));
                  },
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return form;
  }

  testWidgets('a loaded form stays open', (tester) async {
    final context = await open(tester);

    expect(await _Form().loadForm(context, () async {}), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets('a form, whose object does not exist anymore, closes', (
    tester,
  ) async {
    final context = await open(tester);

    final loaded = await _Form().loadForm(
      context,
      () => throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: HttpStatus.notFound,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loaded, isFalse);
    expect(find.text('form'), findsNothing);
    expect(
      find.text(lookupAppLocalizations(const Locale('en')).notFound),
      findsOneWidget,
    );
  });
}
