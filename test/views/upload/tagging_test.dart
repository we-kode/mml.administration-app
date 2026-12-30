import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_add_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/services/upload/tagging.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/views/upload/tagging.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows the open files and all without the filter tag', (
    tester,
  ) async {
    final locales = lookupAppLocalizations(const Locale('en'));
    var session =
        TaggingSession(
            folder: 'raw',
            groups: const [],
            validation: RecordValidation(),
          )
          ..files = [
            for (var i = 1; i < 3; i++)
              TaggingFile(
                path: '$i.wav',
                name: '$i.wav',
                size: 1,
                modified: DateTime(2026),
                processed: i == 1,
              ),
          ];
    TaggingService.getInstance().session.value = session;
    addTearDown(() => TaggingService.getInstance().session.value = null);
    var header = PageHeaderViewModel();
    addTearDown(header.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: header,
        child: MaterialApp(
          theme: wkdTheme(lightColorScheme, lightStatusColors),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: TaggingScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1.wav'), findsNothing);
    expect(find.text('2.wav'), findsOneWidget);
    expect(header.heading, isNotNull);
    expect(header.actions.whereType<ListAddButton>(), hasLength(1));

    await tester.tap(find.widgetWithText(InputChip, locales.taggingOpen));
    await tester.pump();
    // The rows stay visible, while the filter is applied.
    expect(find.text('2.wav'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('1.wav'), findsOneWidget);

    // The processed file is opened again with its menu.
    await tester.tap(find.byIcon(Symbols.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.taggingReopen));
    await tester.pumpAndSettle();
    expect(session.done, 0);

    for (var file in session.files) {
      file.processed = true;
    }
    session.toggleKept(RecordValidationKeys.genre);
    await tester.tap(find.widgetWithText(InputChip, locales.taggingOpen));
    await tester.pumpAndSettle();
    expect(find.text(locales.taggingFinished), findsOneWidget);
    expect(find.byType(InputChip), findsOneWidget);
  });
}
