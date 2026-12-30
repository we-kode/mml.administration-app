import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';
import 'package:mml_admin/view_models/records/edit.dart';
import 'package:mml_admin/view_models/records/record_backup.dart';
import 'package:mml_admin/views/records/edit.dart';

class _ViewModel extends RecordEditViewModel {
  final String owner;

  _ViewModel({this.owner = 'own'});

  @override
  Future<bool> init(BuildContext context, String? recordId) async {
    locales = AppLocalizations.of(context)!;
    instance = 'own';
    record = Record(
      recordId: recordId,
      title: 'Title',
      trackNumber: 7,
      ownerInstance: owner,
    );
    title.text = 'Title';
    validation = RecordValidation(
      validateArtist: RecordValidationState.required,
      validateCover: RecordValidationState.required,
      validateGenre: RecordValidationState.validate,
      genres: 'Song',
    );
    return loadedSuccessfully = true;
  }

  @override
  Future<ModelList> getLanguages() async => ModelList([], 0, 0);

  @override
  Future<ModelList> getArtists(String text) async => ModelList([], 0, 0);

  @override
  Future<ModelList> getAlbums(String text) async => ModelList([], 0, 0);

  @override
  Future<ModelList> getGenres(String text) async => ModelList([], 0, 0);
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> show(WidgetTester tester, _ViewModel vm) async {
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
    LibraryService.getInstance().supported.value = true;
    addTearDown(() => LibraryService.getInstance().supported.value = false);
    await tester.pumpWidget(
      MaterialApp(
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: RecordEditDialog(recordId: 'r', viewModel: vm),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the backup is a section of the general tab', (tester) async {
    await show(tester, _ViewModel());
    expect(find.text(locales.backup), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await show(tester, _ViewModel()..backup = RecordBackupViewModel('r'));
    expect(find.widgetWithText(Tab, locales.backup), findsNothing);
    expect(
      find.widgetWithText(FormSectionTitle, locales.backup),
      findsOneWidget,
    );
    expect(find.text(locales.backupUpload), findsOneWidget);
  });

  testWidgets('fields follow the validation of uploads', (tester) async {
    var vm = _ViewModel();
    await show(tester, vm);

    expect(find.text('${locales.artist} *'), findsOneWidget);
    expect(find.text(locales.genre), findsOneWidget);
    expect(find.text(locales.uploadInvalidCover), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, locales.genre),
      'Other',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(locales.uploadInvalidGenres), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, locales.genre),
      'song',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(locales.uploadInvalidGenres), findsNothing);
  });

  testWidgets('the track number can be changed', (tester) async {
    var vm = _ViewModel();
    await show(tester, vm);
    var field = find.widgetWithText(TextFormField, locales.trackNumber);
    expect(
      find.descendant(of: field, matching: find.text('7')),
      findsOneWidget,
    );

    await tester.enterText(field, '12');
    expect(vm.record.trackNumber, 12);
    await tester.enterText(field, '');
    expect(vm.record.trackNumber, 0);
    expect(vm.validateTrackNumber('2147483648'), locales.invalidTrackNumber);
  });

  testWidgets('metadata of other instances are not validated', (tester) async {
    await show(tester, _ViewModel(owner: 'beta'));

    expect(find.text(locales.uploadInvalidCover), findsNothing);
  });

  testWidgets('errors of the server are shown until the value changes', (
    tester,
  ) async {
    var vm = _ViewModel();
    await show(tester, vm);

    vm.errors = {
      RecordValidationKeys.album: [locales.uploadInvalidAlbums],
    };
    vm.formKey.currentState!.validate();
    await tester.pump();
    expect(find.text(locales.uploadInvalidAlbums), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, locales.album),
      'Known',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(locales.uploadInvalidAlbums), findsNothing);
  });
}
