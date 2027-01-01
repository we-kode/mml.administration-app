import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/router.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<Future<bool>> open(
    WidgetTester tester, {
    bool destructive = false,
  }) async {
    late Future<bool> result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => result = showConfirmDialog(
              context,
              title: 'Approve?',
              message: 'The partner gets the records.',
              action: 'Approve',
              destructive: destructive,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('is confirmed with the named action', (tester) async {
    final result = await open(tester);

    expect(find.text('Approve?'), findsOneWidget);
    expect(find.text('The partner gets the records.'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  testWidgets('is cancelled with cancel and escape', (tester) async {
    var result = await open(tester);
    await tester.tap(find.text(locales.cancel));
    await tester.pumpAndSettle();
    expect(await result, isFalse);

    result = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('stays open, when tapped outside of the dialog', (tester) async {
    await open(tester);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    expect(find.text('Approve?'), findsOneWidget);
  });

  testWidgets('deletes only after the confirmation and tells the result', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (current) {
            context = current;
            return const SizedBox();
          },
        ),
      ),
    );

    Future<(bool, int, Object?)> delete(String button, {Object? error}) async {
      var calls = 0;
      Object? shown;
      final result = deleteConfirmed(context, () async {
        calls++;
        if (error != null) throw error;
      }, onError: (e) => shown = e);
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      return (await result, calls, shown);
    }

    expect(await delete(locales.cancel), (false, 0, null));
    expect(await delete(locales.remove), (true, 1, null));
    expect(await delete(locales.remove, error: 'failed'), (false, 1, 'failed'));
  });

  testWidgets('colors a destructive action as error', (tester) async {
    await open(tester, destructive: true);

    expect(
      tester
          .widget<DialogPrimaryButton>(find.byType(DialogPrimaryButton))
          .destructive,
      isTrue,
    );
  });
}
