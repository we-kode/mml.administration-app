import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/extensions/common/replace_items.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/album.dart';
import 'package:mml_admin/models/library/artist.dart';
import 'package:mml_admin/models/library/genre.dart';
import 'package:mml_admin/view_models/records/record_criteria.dart';

/// Returns the tabs of a form, in which the admin chooses the [genres],
/// [albums] and [artists] of the records, to which a rule applies. The [info]
/// explains, how they are combined.
List<(Tab, Widget)> recordCriteriaTabs(
  AppLocalizations locales,
  RecordCriteria criteria, {
  required List<Genre> genres,
  required List<Album> albums,
  required List<Artist> artists,
  String? info,
}) {
  (Tab, Widget) tab<T extends ModelBase>(
    String name,
    List<T> values,
    Future<ModelList> Function(String? filter) search,
  ) => (
    Tab(text: name),
    SelectionChecklist(
      label: locales.ruleEmptyMatchesAll,
      info: info,
      search: search,
      selected: values,
      onChanged: values.replaceWith,
    ),
  );

  return [
    tab(locales.genres, genres, criteria.loadGenres),
    tab(locales.albums, albums, criteria.loadAlbums),
    tab(locales.artists, artists, criteria.loadArtists),
  ];
}
