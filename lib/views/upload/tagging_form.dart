import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/cover_image.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/keep_value_button.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/components/library/cover_frame.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/extensions/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/record_validation.dart';
import 'package:mml_admin/models/tagging_cover.dart';
import 'package:mml_admin/models/tagging_file.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/record_player.dart';
import 'package:mml_admin/services/tagging_session.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';
import 'package:mml_admin/view_models/side_pane.dart';
import 'package:mml_admin/view_models/upload/tagging_form.dart';
import 'package:mml_admin/views/library/select_cover_dialog.dart';
import 'package:provider/provider.dart';

/// Form with the metadata of a raw file. Saving uploads the file in the
/// background and shows the next open file of the session.
class TaggingForm extends StatefulWidget {
  /// The session of the file.
  final TaggingSession session;

  /// The file shown first.
  final TaggingFile file;

  /// Creates the view model of a file; tests pass their own.
  final TaggingFormViewModel Function(TaggingSession, TaggingFile)?
  createViewModel;

  /// Initializes the form.
  const TaggingForm({
    super.key,
    required this.session,
    required this.file,
    this.createViewModel,
  });

  @override
  State<TaggingForm> createState() => _TaggingFormState();
}

class _TaggingFormState extends State<TaggingForm> {
  late TaggingFormViewModel _vm = _create(widget.file);

  /// Number of shown files, so every file gets new fields.
  int _shown = 0;

  TaggingFormViewModel _create(TaggingFile file) =>
      widget.createViewModel?.call(widget.session, file) ??
      TaggingFormViewModel(widget.session, file);

  /// Whether leaving the form keeps the entered values for the next file.
  bool _keepsValues = true;

  @override
  void initState() {
    super.initState();
    widget.session.selected
      ..value = widget.file
      ..addListener(_onSelected);
  }

  @override
  void dispose() {
    widget.session
      ..unsaved = _keepsValues && _vm.changed ? _vm.draft.copy() : null
      ..selected.removeListener(_onSelected)
      ..selected.value = null;
    _stopPlayer();
    _vm.dispose();
    super.dispose();
  }

  /// Shows the file chosen in the list. Entered values apply to it.
  void _onSelected() {
    var file = widget.session.selected.value;
    if (file == null || file == _vm.file) {
      return;
    }

    _stopPlayer();
    _vm.changed ? _vm.changeFile(file) : _show(file);
  }

  void _stopPlayer() {
    var player = RecordPlayerService.getInstance();
    if (player.current.value == RecordPlayerService.fileId(_vm.file.path)) {
      unawaited(player.stop());
    }
  }

  /// Shows the [file] with new fields.
  void _show(TaggingFile file) {
    var previous = _vm;
    setState(() {
      _vm = _create(file);
      _shown++;
    });
    // The fields of the previous file still use its view model in this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  void _close() {
    _keepsValues = false;
    Navigator.pop(context, false);
  }

  Future<void> _save() async {
    var locales = AppLocalizations.of(context)!;
    var messenger = MessengerService.getInstance();
    var pane = Provider.of<SidePaneController?>(context, listen: false);
    if (!await _vm.save()) {
      messenger.showMessage(locales.taggingFileChanged);
      return;
    }
    if (!mounted) {
      return;
    }

    _stopPlayer();
    widget.session.unsaved = null;
    var next = widget.session.nextOpen(_vm.file);
    if (next == null) {
      messenger.showMessage(locales.taggingFinished);
      _close();
      return;
    }

    _show(next);
    widget.session.selected.value = next;
    pane?.mark(next.path);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => _form(RecordPlayerService.fileId(_vm.file.path)),
    );
  }

  /// Returns the form of the file, which is played with the [id].
  Widget _form(String id) {
    return FormPane(
      key: ValueKey(_shown),
      title: _vm.file.name,
      requireChange: false,
      reloads: _vm.reloads,
      hasUnsaved: () => _vm.changed,
      onClose: _close,
      onSave: _save,
      actions: [RecordPlayButton(recordId: id)],
      headerBottom: RecordPlayerBar(key: ValueKey(id), recordId: id),
      // The context below the form reports the changes made without typing.
      child: Builder(builder: _fields),
    );
  }

  Widget _fields(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var draft = _vm.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(context, locales),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _trackField(locales),
                  verticalSpacer,
                  _titleField(locales),
                ],
              ),
            ),
          ],
        ),
        verticalSpacer,
        _tagField(
          locales,
          RecordValidationKeys.artist,
          locales.artist,
          draft.artist,
          _vm.getArtists,
          (value) => draft.artist = value,
        ),
        verticalSpacer,
        _tagField(
          locales,
          RecordValidationKeys.album,
          locales.album,
          draft.album,
          _vm.getAlbums,
          (value) => draft.album = value,
          canKeep: false,
        ),
        verticalSpacer,
        _tagField(
          locales,
          RecordValidationKeys.genre,
          locales.genre,
          draft.genre,
          _vm.getGenres,
          (value) => draft.genre = value,
        ),
        verticalSpacer,
        LanguageField(
          label: _vm.label(RecordValidationKeys.language, locales.language),
          value: draft.language,
          load: _vm.getLanguages,
          suffix: _keepButton(RecordValidationKeys.language),
          validator: (value) =>
              _vm.validate(locales, RecordValidationKeys.language, value),
          onChanged: (value) => draft.language = value,
        ),
      ],
    );
  }

  Widget _keepButton(String key) => KeepValueButton(
    kept: widget.session.kept.contains(key),
    onPressed: () => _vm.toggleKept(key),
  );

  Widget _trackField(AppLocalizations locales) => TextFormField(
    initialValue: _vm.draft.trackNumber?.toString() ?? '',
    autofocus: _vm.draft.trackNumber == null,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(labelText: locales.trackNumber.required),
    autovalidateMode: AutovalidateMode.always,
    validator: (value) => _vm.validateTrack(locales, value),
    onChanged: (value) => _vm.draft.trackNumber = int.tryParse(value),
  );

  Widget _titleField(AppLocalizations locales) => TextFormField(
    initialValue: _vm.draft.title ?? '',
    autofocus: _vm.draft.trackNumber != null && (_vm.draft.title ?? '').isEmpty,
    decoration: InputDecoration(
      labelText: _vm.label(RecordValidationKeys.title, locales.title),
      helperText: _vm.defaults.title
          ? locales.taggingTitleAi
          : locales.taggingTitleFile,
      suffixIcon: _keepButton(RecordValidationKeys.title),
    ),
    autovalidateMode: AutovalidateMode.always,
    validator: (value) =>
        _vm.validate(locales, RecordValidationKeys.title, value),
    onChanged: (value) => _vm.draft.title = value,
  );

  Widget _tagField(
    AppLocalizations locales,
    String key,
    String label,
    String? value,
    Future<ModelList> Function(String text) load,
    ValueChanged<String> onChanged, {
    bool canKeep = true,
  }) => TagField(
    label: _vm.label(key, label),
    value: value,
    load: load,
    suffix: canKeep ? _keepButton(key) : null,
    validator: (value) => _vm.validate(locales, key, value),
    onChanged: (value) => _vm.changeMatched(() => onChanged(value)),
  );

  /// Creates the cover with the menu to choose it.
  Widget _cover(BuildContext context, AppLocalizations locales) {
    var theme = Theme.of(context);
    var cover = _vm.cover;
    String? validate(Object? _) => _vm.validate(
      locales,
      RecordValidationKeys.cover,
      cover == null ? null : 'cover',
    );
    var error = validate(null);
    void change(TaggingCover? changed) {
      _vm.changeCover(changed);
      if (context.mounted) {
        FormPane.markChanged(context);
      }
    }

    return FormField<Object>(
      validator: validate,
      builder: (_) => SizedBox(
        width: _coverSize,
        child: Column(
          spacing: WkdSpace.s1,
          children: [
            CoverFrame(
              size: _coverSize,
              image: cover == null
                  ? null
                  : cover.image != null
                  ? Image.memory(cover.image!, fit: BoxFit.cover)
                  : CoverImage(cover.fileName!, fit: BoxFit.cover),
              actions: [
                (
                  Symbols.imagesmode,
                  locales.coverFromLibrary,
                  () async {
                    var chosen = await showDialog<Cover>(
                      context: context,
                      builder: (context) => const SelectCoverDialog(),
                    );
                    if (chosen != null) {
                      change(
                        TaggingCover.library(chosen.coverId, chosen.fileName),
                      );
                    }
                  },
                ),
                (
                  Symbols.upload,
                  locales.uploadImage,
                  () async {
                    var image = await CoverActions.pickImage(locales);
                    if (image != null) {
                      change(TaggingCover.image(image));
                    }
                  },
                ),
                if (_vm.draft.cover != null)
                  (Symbols.hide_image, locales.removeCover, () => change(null)),
              ],
            ),
            if (error != null || _vm.isCoverMatched)
              Text(
                error ?? locales.taggingCoverAuto,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: error == null
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Size of the cover (7rem).
const double _coverSize = WkdSpace.s4 * 7;
