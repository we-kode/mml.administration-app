import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/records/record.dart';

/// Loads the genres, albums and artists, by which rules select records.
mixin RecordCriteria {
  final RecordService _records = RecordService.getInstance();

  /// Loads the genres, whose names contain the [filter].
  Future<ModelList> loadGenres(String? filter) =>
      _records.getGenres(filter, null, _take);

  /// Loads the albums, whose names contain the [filter].
  Future<ModelList> loadAlbums(String? filter) =>
      _records.getAlbums(filter, null, _take);

  /// Loads the artists, whose names contain the [filter].
  Future<ModelList> loadArtists(String? filter) =>
      _records.getArtists(filter, null, _take);
}

/// Number of genres, albums or artists loaded per search.
const int _take = 100;
