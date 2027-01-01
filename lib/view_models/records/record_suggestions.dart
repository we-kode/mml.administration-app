import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/records/record.dart';

/// Loads the known values, which the fields of a record suggest.
mixin RecordSuggestions {
  /// Service used to load the values.
  RecordService get recordService;

  /// Returns the artists of the records, whose names contain the [text].
  Future<ModelList> getArtists(String text) =>
      recordService.getArtists(text, 0, suggestionsTake);

  /// Returns the albums of the records, whose names contain the [text].
  Future<ModelList> getAlbums(String text) =>
      recordService.getAlbums(text, 0, suggestionsTake);

  /// Returns the genres of the records, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      recordService.getGenres(text, 0, suggestionsTake);

  /// Returns the languages of the records.
  Future<ModelList> getLanguages() =>
      recordService.getLanguages(null, 0, _languagesTake);
}

/// Number of languages of the records loaded for the form.
const int _languagesTake = 200;
