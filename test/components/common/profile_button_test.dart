import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/profile_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  test('initials are taken from up to two parts of the name', () {
    expect(ProfileButton.initials('anna beispiel'), 'AB');
    expect(ProfileButton.initials('max.mustermann@example.org'), 'MM');
    expect(ProfileButton.initials('admin'), 'A');
    expect(ProfileButton.initials('  '), isNull);
    expect(ProfileButton.initials(null), isNull);
  });

  testWidgets('the menu shows the profile and calls the chosen action', (
    tester,
  ) async {
    var calls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: ProfileButton(
              name: 'anna beispiel',
              server: 'media.example.org',
              onSettings: () => calls.add('settings'),
              onLogout: () => calls.add('logout'),
            ),
          ),
        ),
      ),
    );
    var locales = lookupAppLocalizations(const Locale('en'));

    expect(find.text('AB'), findsOneWidget);

    await tester.tap(find.byTooltip(locales.profile));
    await tester.pumpAndSettle();

    expect(find.text('anna beispiel'), findsOneWidget);
    expect(find.text('media.example.org'), findsOneWidget);

    await tester.tap(find.text(locales.settings));
    await tester.pumpAndSettle();
    expect(calls, ['settings']);

    await tester.tap(find.byTooltip(locales.profile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.logout));
    await tester.pumpAndSettle();
    expect(calls, ['settings', 'logout']);
  });

  testWidgets('the appearance is chosen in its menu row', (tester) async {
    ThemeMode? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: ProfileButton(
              name: 'anna',
              server: 'media.example.org',
              themeMode: ThemeMode.system,
              onThemeMode: (mode) => chosen = mode,
              onSettings: () {},
              onLogout: () {},
            ),
          ),
        ),
      ),
    );
    var locales = lookupAppLocalizations(const Locale('en'));

    await tester.tap(find.byTooltip(locales.profile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.themeDark));
    await tester.pumpAndSettle();

    expect(chosen, ThemeMode.dark);
  });
}
