import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mml_admin/components/forms/ai_suggestion_button.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/cover_image.dart';
import 'package:mml_admin/components/library/cover_frame.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/views/library/select_cover_dialog.dart';
import 'package:flutter/services.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/view_models/records/edit.dart';
import 'package:mml_admin/views/records/record_backup_view.dart';

/// Metadata, cover and backup of a record.
class RecordMetadataTab extends StatelessWidget {
  /// View model of the form.
  final RecordEditViewModel vm;

  /// Saves and closes the form.
  final VoidCallback onSave;

  /// Initializes the tab.
  const RecordMetadataTab({super.key, required this.vm, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!vm.isEditable) ...[
          _notOwnedBanner(context),
          const SizedBox(height: WkdSpace.s4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(context),
            const SizedBox(width: WkdSpace.s4),
            Expanded(child: _column([_trackField(), _titleField(context)])),
          ],
        ),
        verticalSpacer,
        _tagField(
          RecordValidationKeys.artist,
          vm.locales.artist,
          vm.record.artist,
          vm.getArtists,
          (value) => vm.record.artist = value,
        ),
        verticalSpacer,
        _tagField(
          RecordValidationKeys.album,
          vm.locales.album,
          vm.record.album,
          vm.getAlbums,
          (value) => vm.record.album = value,
        ),
        verticalSpacer,
        _tagField(
          RecordValidationKeys.genre,
          vm.locales.genre,
          vm.record.genre,
          vm.getGenres,
          vm.changeGenre,
        ),
        verticalSpacer,
        LanguageField(
          key: ValueKey(vm.languageRevision),
          label: vm.label(RecordValidationKeys.language, vm.locales.language),
          validator: (value) =>
              vm.validate(RecordValidationKeys.language, value),
          value: vm.record.language,
          load: vm.getLanguages,
          enabled: vm.canEditMetadata,
          suffix: vm.suggestions.language
              ? AiSuggestionButton(
                  tooltip: vm.locales.aiSuggestLanguage,
                  busyTooltip: vm.locales.aiSuggestingLanguage,
                  busy: vm.suggestingLanguage,
                  onPressed: () => _suggest(context, vm.suggestLanguage),
                )
              : null,
          onChanged: (value) {
            vm.clearBackendErrors(RecordValidationKeys.language);
            vm.record.language = value;
          },
          onSubmitted: onSave,
        ),
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(vm.locales.makeUndeletable),
          value: vm.record.locked ?? false,
          onChanged: vm.canLock ? (value) => vm.lock() : null,
        ),
        if (vm.backup case var backup?) ...[
          FormSectionTitle(vm.locales.backup),
          RecordBackupView(viewModel: backup),
        ],
      ],
    );
  }

  /// Size of the cover (7rem).
  static const double _coverSize = WkdSpace.s4 * 7;

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) verticalSpacer,
        children[i],
      ],
    ],
  );

  Widget _tagField(
    String key,
    String label,
    String? value,
    Future<ModelList> Function(String text) load,
    ValueChanged<String> onChanged,
  ) => TagField(
    label: vm.label(key, label),
    validator: (value) => vm.validate(key, value),
    value: value,
    load: load,
    enabled: vm.canEditMetadata,
    onChanged: (value) {
      vm.clearBackendErrors(key);
      onChanged(value);
    },
    onSubmitted: onSave,
  );

  Widget _trackField() => TextFormField(
    initialValue: (vm.record.trackNumber ?? 0) > 0
        ? '${vm.record.trackNumber}'
        : '',
    enabled: vm.canChangeTrackNumber,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: vm.label(RecordValidationKeys.number, vm.locales.trackNumber),
    ),
    autovalidateMode: AutovalidateMode.always,
    validator: vm.validateTrackNumber,
    onChanged: (value) {
      vm.clearBackendErrors(RecordValidationKeys.number);
      vm.record.trackNumber = int.tryParse(value) ?? 0;
    },
    onFieldSubmitted: (_) => onSave(),
  );

  Widget _titleField(BuildContext context) => TextFormField(
    controller: vm.title,
    onFieldSubmitted: (_) => onSave(),
    enabled: vm.canEditMetadata,
    decoration: InputDecoration(
      labelText: vm.locales.title.required,
      suffixIcon: vm.suggestions.title
          ? AiSuggestionButton(
              tooltip: vm.locales.aiSuggestTitle,
              busyTooltip: vm.locales.aiSuggestingTitle,
              busy: vm.suggestingTitle,
              onPressed: () => _suggest(context, vm.suggestTitle),
            )
          : null,
    ),
    onSaved: (value) => vm.record.title = value,
    onChanged: (value) {
      vm.clearBackendErrors(RecordValidationKeys.title);
      vm.record.title = value;
    },
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: vm.validateTitle,
  );

  /// Runs the [suggest] of the AI and marks the form as changed, if it filled
  /// the field.
  Future<void> _suggest(
    BuildContext context,
    Future<bool> Function() suggest,
  ) async {
    if (await suggest() && context.mounted) {
      FormPane.markChanged(context);
    }
  }

  /// Runs the [change] of the cover and marks the form as changed.
  Future<void> _changeCover(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    await change();
    if (context.mounted) {
      FormPane.markChanged(context);
    }
  }

  Widget _coverImage(BuildContext context) => vm.newCover != null
      ? Image.memory(vm.newCover!, fit: BoxFit.cover)
      : vm.chosenCover != null
      ? CoverImage(vm.chosenCover!.fileName, fit: BoxFit.cover)
      : vm.record.getAvatar(context)!;

  /// Creates the cover with the menu to change or remove it.
  Widget _cover(BuildContext context) {
    String? validate(Object? _) => vm.canChangeCover
        ? vm.validate(RecordValidationKeys.cover, vm.hasCover ? 'cover' : null)
        : null;
    var error = validate(null);
    return FormField<Object>(
      validator: validate,
      builder: (field) => SizedBox(
        width: _coverSize,
        child: Column(
          spacing: WkdSpace.s1,
          children: [
            CoverFrame(
              image: vm.hasCover ? _coverImage(context) : null,
              size: _coverSize,
              actions: vm.canChangeCover ? _coverActions(context) : const [],
            ),
            if (error != null)
              Text(
                error,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<(IconData, String, VoidCallback)> _coverActions(BuildContext context) =>
      [
        if (vm.hasLibrary)
          (
            Symbols.imagesmode,
            vm.locales.coverFromLibrary,
            () async {
              var cover = await showDialog<Cover>(
                context: context,
                builder: (context) => const SelectCoverDialog(),
              );
              if (cover != null && context.mounted) {
                await _changeCover(context, () async => vm.chooseCover(cover));
              }
            },
          ),
        (
          Symbols.upload,
          vm.locales.uploadImage,
          () => _changeCover(context, vm.pickCover),
        ),
        if (vm.hasCover)
          (
            Symbols.hide_image,
            vm.locales.removeCover,
            () => _changeCover(context, vm.removeCover),
          ),
      ];

  Widget _notOwnedBanner(BuildContext context) {
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return Container(
      padding: const EdgeInsets.all(WkdSpace.s3),
      decoration: BoxDecoration(
        color: status.warningContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: Row(
        children: [
          Icon(Symbols.warning, color: status.onWarningContainer),
          const SizedBox(width: WkdSpace.s3),
          Expanded(
            child: Text(
              vm.locales.notOwned(vm.record.ownerInstance ?? ''),
              style: TextStyle(color: status.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}
