import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record_validation.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/record_validation_state.dart';
import 'package:mml_admin/view_models/settings/settings_upload_validation.dart';
import 'package:provider/provider.dart';

/// Form to edit the validation of uploaded records, shown in a side sheet.
class SettingsUploadValidationScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsUploadValidationScreen({super.key});

  /// Builds the form.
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

        return FormPane(
          title: locales.uploadValidation,
          onClose: vm.abort,
          onSave: vm.save,
          child: AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return result
                  ? Form(
                      key: vm.uploadValidationSettingsKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: WkdSpace.s3,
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
                                  helperText: vm.locales.uploadValidAlbumInfo,
                                ),
                                initialValue: vm.model.albums ?? '',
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
                                  helperText: vm.locales.uploadValidGenreInfo,
                                ),
                                initialValue: vm.model.genres ?? '',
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
                              helperText: vm.locales.uploadValidFilenameInfo,
                            ),
                            initialValue:
                                vm.model.fileNameTemplate == null ||
                                    vm.model.fileNameTemplate!.isEmpty
                                ? '(.*)'
                                : vm.model.fileNameTemplate,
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
                    )
                  : Container();
            },
          ),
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
        return ListTile(
          contentPadding: EdgeInsets.zero,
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
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Symbols.close),
                    tooltip: vm.locales.doNotValidate,
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Symbols.check),
                    tooltip: vm.locales.validate,
                  ),
                  ButtonSegment(
                    value: 2,
                    icon: const Icon(Symbols.done_all),
                    tooltip: vm.locales.required,
                  ),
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
        );
      },
    );
  }
}
