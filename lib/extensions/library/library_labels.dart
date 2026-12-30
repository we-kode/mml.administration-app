import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/types/library/library_section.dart';

/// Translated texts of the catalog.
extension LibraryLabels on AppLocalizations {
  /// Returns the name and the icon of the [section].
  (String, IconData) librarySection(LibrarySection section) =>
      switch (section) {
        LibrarySection.genres => (genres, Symbols.genres),
        LibrarySection.artists => (artists, Symbols.person),
        LibrarySection.albums => (albums, Symbols.library_music),
        LibrarySection.covers => (covers, Symbols.imagesmode),
      };

  /// Returns the title of the form of an entry of the [section], which can
  /// be changed or is only shown.
  String libraryForm(LibrarySection section, {required bool editable}) =>
      switch (section) {
        LibrarySection.genres => editable ? editGenre : genre,
        LibrarySection.artists => editable ? editArtist : artist,
        LibrarySection.albums => editable ? editAlbum : album,
        LibrarySection.covers => editable ? editCover : cover,
      };

  /// Returns the title of the form, which adds an entry to the [section].
  String libraryCreate(LibrarySection section) => switch (section) {
    LibrarySection.genres => createGenre,
    LibrarySection.artists => createArtist,
    LibrarySection.albums => createAlbum,
    LibrarySection.covers => createCover,
  };

  /// Returns what the [entry] is assigned to.
  String entryUsage(LibraryEntry entry) => _joined([
    if (entry.records > 0) usageRecords(entry.records),
    if (entry.shareRules > 0) usageShareRules(entry.shareRules),
    if (entry.syncRules > 0) usageSyncRules(entry.syncRules),
    if (entry.covers > 0) usageCovers(entry.covers),
    if (entry.ai) usageAi,
    if (entry.bitrate != null) usageBitrate,
    if (entry.uploadValidation) usageValidation,
  ]);

  /// Returns what the [cover] is assigned to.
  String coverUsage(Cover cover) => _joined([
    if (cover.records > 0) usageRecords(cover.records),
    if (cover.isDefault)
      usageDefault(
        [
          if (cover.genres.isNotEmpty) usageGenres(cover.genres.length),
          if (cover.artists.isNotEmpty) usageArtists(cover.artists.length),
          if (cover.albums.isNotEmpty) usageAlbums(cover.albums.length),
        ].join(', '),
      ),
  ]);

  /// Returns the name of the [cover] or what describes it best without name.
  String coverName(Cover cover) =>
      [
        cover.name,
        cover.description,
      ].firstWhere((name) => name?.isNotEmpty ?? false, orElse: () => null) ??
      coverWithoutName;

  String _joined(List<String> usages) =>
      usages.isEmpty ? unassigned : usages.join(' · ');
}
