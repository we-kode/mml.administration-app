import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/models/share/share_response.dart';
import 'package:mml_admin/views/records/share_dialog.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester, {
    required bool ask,
    required CreateShareLink create,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ShareDialog(options: ShareOptions(), ask: ask, create: create),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the created link as the second step', (tester) async {
    bool? usedAsDefault;
    await show(
      tester,
      ask: true,
      create: (options, useAsDefault) async {
        usedAsDefault = useAsDefault;
        return const ShareResponse(
          url: 'https://localhost/s/1',
          shared: 1,
          skipped: 0,
        );
      },
    );
    expect(find.byType(CopyField), findsNothing);

    await tester.tap(find.text(locales.shareUseAsDefault));
    await tester.tap(find.widgetWithText(FilledButton, locales.share));
    await tester.pumpAndSettle();

    expect(usedAsDefault, isTrue);
    expect(find.byType(CopyField), findsOneWidget);
    expect(find.text('https://localhost/s/1'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, locales.share), findsNothing);
  });

  testWidgets('stays at the options, when the link was not created', (
    tester,
  ) async {
    await show(tester, ask: true, create: (_, _) async => null);

    await tester.tap(find.widgetWithText(FilledButton, locales.share));
    await tester.pumpAndSettle();

    expect(find.byType(CopyField), findsNothing);
    expect(find.text(locales.shareUseAsDefault), findsOneWidget);
  });

  testWidgets('creates the link right away with the defaults', (tester) async {
    await show(
      tester,
      ask: false,
      create: (_, _) async => const ShareResponse(
        url: 'https://localhost/s/2',
        shared: 1,
        skipped: 0,
      ),
    );

    expect(find.text('https://localhost/s/2'), findsOneWidget);
    expect(find.text(locales.shareUseAsDefault), findsNothing);
  });
}
