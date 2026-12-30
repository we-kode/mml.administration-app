import 'package:mml_admin/types/roles/permissions.dart';

/// Sections of the catalog with the values and covers of the records.
enum LibrarySection {
  /// Genres of records.
  genres(
    Permissions.genresView,
    Permissions.genresCreate,
    Permissions.genresEdit,
    Permissions.genresDelete,
  ),

  /// Artists of records.
  artists(
    Permissions.artistsView,
    Permissions.artistsCreate,
    Permissions.artistsEdit,
    Permissions.artistsDelete,
  ),

  /// Albums of records.
  albums(
    Permissions.albumsView,
    Permissions.albumsCreate,
    Permissions.albumsEdit,
    Permissions.albumsDelete,
  ),

  /// Covers of records.
  covers(
    Permissions.coversView,
    Permissions.coversCreate,
    Permissions.coversEdit,
    Permissions.coversDelete,
  );

  /// Permission to see the section.
  final String view;

  /// Permission to add entries.
  final String create;

  /// Permission to change entries.
  final String edit;

  /// Permission to delete entries.
  final String delete;

  const LibrarySection(this.view, this.create, this.edit, this.delete);
}
