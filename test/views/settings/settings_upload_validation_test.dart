import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/tag_list_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';
import 'package:mml_admin/view_models/settings/settings_upload_validation.dart';
import 'package:mml_admin/views/settings/settings_upload_validation.dart';

class _ViewModel extends SettingsUploadValidationViewModel {
  @override
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    model = RecordValidation(
      validateAlbum: RecordValidationState.doNotValidate,
      validateGenre: RecordValidationState.validate,
      genres: 'Song,Sermon',
    );
    return true;
  }
}

void main() {
  testWidgets('valid names are only shown for validated tags', (tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var vm = _ViewModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: SettingsUploadValidationScreen(viewModel: vm)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TagListField), findsOneWidget);
    expect(find.text('Sermon'), findsOneWidget);

    Finder segment(IconData icon) => find.descendant(
      of: find.widgetWithText(ListTile, vm.locales.uploadValidGenre),
      matching: find.byIcon(icon),
    );
    await tester.tap(segment(Symbols.close));
    await tester.pumpAndSettle();
    expect(find.byType(TagListField), findsNothing);
    expect(vm.model.genres, 'Song,Sermon');

    await tester.tap(segment(Symbols.check));
    await tester.pumpAndSettle();
    expect(find.text('Sermon'), findsOneWidget);
  });
}
