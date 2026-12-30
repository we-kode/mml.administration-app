import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/federation/invitations.dart';
import 'package:mml_admin/views/federation/invitations.dart';

void main() {
  testWidgets('the form starts with the validity and closes without an '
      'invitation', (tester) async {
    final locales = lookupAppLocalizations(const Locale('en'));
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showSideSheet<bool>(
              context: context,
              builder: (context) =>
                  InvitationDialog(vm: InvitationsViewModel()),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(locales.invitationNew), findsOneWidget);
    expect(find.text(locales.create), findsOneWidget);
    expect(find.text(locales.durationHours(24)), findsWidgets);
    expect(find.text(locales.invitationCode), findsOneWidget);

    await tester.tap(find.byTooltip('${locales.cancel} (Esc)'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(find.text(locales.invitationNew), findsNothing);
  });
}
