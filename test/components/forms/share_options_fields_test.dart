import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/share_options_fields.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/share/share_options.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('switches allow listening of the options', (tester) async {
    var options = ShareOptions();
    await pump(tester, ShareOptionsFields(options: options));

    var tile = find.widgetWithText(
      WkdSwitchTile,
      'Allow listening in the browser',
    );
    expect(tile, findsOneWidget);
    expect(tester.widget<WkdSwitchTile>(tile).value, isTrue);

    await tester.tap(find.descendant(of: tile, matching: find.byType(Switch)));
    await tester.pump();

    expect(options.allowListening, isFalse);
    expect(tester.widget<WkdSwitchTile>(tile).value, isFalse);
  });
}
