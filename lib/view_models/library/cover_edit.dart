import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';

/// View model of the form of a cover.
class CoverEditViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  /// Id of the cover or null to create one.
  final String? id;

  final CoverService _service;
  final RecordService _recordService = RecordService.getInstance();

  /// Key of the form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// The cover or null, until it is loaded.
  Cover? cover;

  /// The new image or null, if the image is kept.
  Uint8List? image;

  /// Initializes the view model with the [service] to use.
  CoverEditViewModel(this.id, {CoverService? service})
    : _service = service ?? CoverService.getInstance();

  /// Whether the cover can be changed.
  bool get canEdit => PermissionService.getInstance().can([
    id == null ? Permissions.coversCreate : LibrarySection.covers.edit,
  ]);

  /// Whether the records with the cover can be shown.
  bool get canViewRecords =>
      PermissionService.getInstance().can([Permissions.recordsView]);

  /// Whether the AI can create an image for the cover.
  bool get canDesign =>
      canEdit && (AiService.getInstance().status.value?.coverDesign ?? false);

  /// Whether the cover has an image.
  bool get hasImage => image != null || (cover?.fileName.isNotEmpty ?? false);

  /// Loads the cover.
  Future<bool> init(BuildContext context) => loadForm(context, () async {
    cover = id == null ? Cover() : await _service.get(id!);
    notifyListeners();
  });

  /// Loads the records with the cover.
  Future<ModelList> loadRecords(int offset, int take) => _recordService
      .getRecords(null, offset, take, null, cover: cover!.fileName);

  /// Lets the admin pick a new image. Returns whether one was picked.
  Future<bool> pickImage(AppLocalizations locales) async {
    var picked = await CoverActions.pickImage(locales);
    if (picked != null) {
      setImage(picked);
    }
    return picked != null;
  }

  /// Uses the new image with the [content].
  void setImage(Uint8List content) {
    image = content;
    notifyListeners();
  }

  /// Loads the genres, artists or albums of the [section] with the [filter].
  Future<ModelList> loadValues(LibrarySection section, String? filter) =>
      switch (section) {
        LibrarySection.genres => _recordService.getGenres(filter, 0, _take),
        LibrarySection.artists => _recordService.getArtists(filter, 0, _take),
        _ => _recordService.getAlbums(filter, 0, _take),
      };

  /// Replaces the [values] the cover is the default of by the [items].
  void replaceValues<T>(List<T> values, List<ModelBase> items) => values
    ..clear()
    ..addAll(items.cast<T>());

  /// Saves the cover. If another cover has the new image already, merging
  /// both is offered.
  Future<void> save(BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var nav = Navigator.of(context);
    var route = ModalRoute.of(context);
    var messenger = MessengerService.getInstance();
    Cover? existing;
    var done = await saveForm(
      formKey,
      () async => existing = await _service.save(cover!, image: image),
      onError: (error) {
        if (error.response?.statusCode == HttpStatus.badRequest) {
          messenger.showMessage(locales.invalidCover);
        }
      },
    );
    if (!done) {
      return;
    }

    if (existing == null) {
      await _reload();
      nav.pop(true);
      return;
    }

    if (id == null) {
      messenger.showMessage(locales.coverExists);
      return;
    }

    if (!context.mounted ||
        !await showConfirmDialog(
          context,
          title: locales.mergeCoverQuestion,
          message: locales.mergeCoverMessage(locales.coverUsage(cover!)),
          action: locales.merge,
        )) {
      return;
    }

    try {
      await _service.merge(id!, existing!.coverId!);
    } catch (_) {
      // Errors are shown by the api service.
      return;
    }

    // Saved forms stay open, but the cover of this one does not exist anymore.
    nav.pop(true);
    if (route?.isCurrent ?? false) {
      nav.pop();
    }
  }

  /// Shows the stored image after saving, because the form can stay open.
  Future<void> _reload() async {
    if (id == null || image == null) {
      return;
    }

    try {
      cover = await _service.get(id!);
      image = null;
      notifyListeners();
    } catch (_) {
      // The new image is still shown.
    }
  }
}

/// Number of genres, artists or albums loaded per search.
const int _take = 100;
