import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record_validation.dart';
import 'package:mml_admin/types/record_validation_state.dart';
import 'package:mml_admin/view_models/settings/settings_upload_validation.dart';
import 'package:provider/provider.dart';

class SettingsUploadValidationScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsUploadValidationScreen({super.key});

  /// Builds the clients overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsUploadValidationViewModel>(
      create: (context) => SettingsUploadValidationViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsUploadValidationViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return AlertDialog(
          title: Text(locales.uploadValidation),
          content: FutureBuilder(
            future: vm.init(context),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [CircularProgressIndicator()],
                );
              }

              return snapshot.data!
                  ? Form(
                      key: vm.uploadValidationSettingsKey,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidLanguage,
                              Symbols.translate,
                              RecordValidationKeys.language,
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidTitle,
                              Symbols.title,
                              RecordValidationKeys.title,
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidArtist,
                              Symbols.person,
                              RecordValidationKeys.artist,
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidNumber,
                              Symbols.tag,
                              RecordValidationKeys.number,
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidCover,
                              Symbols.image,
                              RecordValidationKeys.cover,
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidAlbum,
                              Symbols.library_music,
                              RecordValidationKeys.album,
                            ),
                            Consumer<SettingsUploadValidationViewModel>(
                              builder: (context, vm, _) {
                                return TextFormField(
                                  onFieldSubmitted: (_) => vm.save(),
                                  enabled:
                                      vm.model.validateAlbum != null &&
                                      vm.model.validateAlbum !=
                                          RecordValidationState.doNotValidate,
                                  decoration: InputDecoration(
                                    labelText: vm.locales.uploadValidAlbums,
                                    hintText: vm.locales.uploadValidAlbumInfo,
                                  ),
                                  initialValue: vm.model.albums ?? '',
                                  onSaved: (String? value) {
                                    vm.model.albums = value;
                                  },
                                  onChanged: (String? value) {
                                    vm.model.albums = value;
                                  },
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                );
                              },
                            ),
                            _switchFormField(
                              vm,
                              vm.locales.uploadValidGenre,
                              Symbols.genres,
                              RecordValidationKeys.genre,
                            ),
                            Consumer<SettingsUploadValidationViewModel>(
                              builder: (context, vm, _) {
                                return TextFormField(
                                  onFieldSubmitted: (_) => vm.save(),
                                  enabled:
                                      vm.model.validateGenre != null &&
                                      vm.model.validateGenre !=
                                          RecordValidationState.doNotValidate,
                                  decoration: InputDecoration(
                                    labelText: vm.locales.uploadValidGenres,
                                    hintText: vm.locales.uploadValidGenreInfo,
                                  ),
                                  initialValue: vm.model.genres ?? '',
                                  onSaved: (String? value) {
                                    vm.model.genres = value;
                                  },
                                  onChanged: (String? value) {
                                    vm.model.genres = value;
                                  },
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                );
                              },
                            ),
                            TextFormField(
                              onFieldSubmitted: (_) => vm.save(),
                              decoration: InputDecoration(
                                labelText: vm.locales.uploadValidFilename,
                                hintText: vm.locales.uploadValidFilenameInfo,
                              ),
                              initialValue:
                                  vm.model.fileNameTemplate == null ||
                                      vm.model.fileNameTemplate!.isEmpty
                                  ? '(.*)'
                                  : vm.model.fileNameTemplate,
                              onSaved: (String? value) {
                                vm.model.fileNameTemplate =
                                    value == null || value.isEmpty
                                    ? '(.*)'
                                    : value;
                              },
                              onChanged: (String? value) {
                                vm.model.fileNameTemplate =
                                    value == null || value.isEmpty
                                    ? '(.*)'
                                    : value;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container();
            },
          ),
          actions: _createActions(context, vm),
        );
      },
    );
  }

  /// Creates a switch form field
  FormField<RecordValidationState> _switchFormField(
    SettingsUploadValidationViewModel vm,
    String title,
    IconData icon,
    String modelValue,
  ) {
    return FormField<RecordValidationState>(
      initialValue: vm.model[modelValue],
      builder: (FormFieldState<RecordValidationState> field) {
        return InputDecorator(
          decoration: const InputDecoration(border: InputBorder.none),
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: Consumer<SettingsUploadValidationViewModel>(
              builder: (context, vm, _) {
                final colors = Theme.of(context).colorScheme;
                final selected = vm.validationState(modelValue);
                final selectedColor = [
                  colors.tertiaryContainer,
                  colors.secondaryContainer,
                  colors.primaryContainer,
                ][selected];
                return SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 0, icon: Icon(Symbols.close)),
                    ButtonSegment(value: 1, icon: Icon(Symbols.check)),
                    ButtonSegment(value: 2, icon: Icon(Symbols.done_all)),
                  ],
                  selected: {selected},
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: selectedColor,
                    selectedForegroundColor: colors.onSurfaceVariant,
                  ),
                  onSelectionChanged: (selection) {
                    vm.update(modelValue, selection.first);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Creates a list of action widgets that should be shown at the bottom of the
  /// edit dialog.
  List<Widget> _createActions(
    BuildContext context,
    SettingsUploadValidationViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;

    return [
      TextButton(onPressed: vm.abort, child: Text(locales.cancel)),
      TextButton(onPressed: vm.save, child: Text(locales.save)),
    ];
  }
}
