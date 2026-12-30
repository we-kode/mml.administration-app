import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/library/album.dart';
import 'package:mml_admin/models/library/artist.dart';
import 'package:mml_admin/models/library/genre.dart';

part 'cover.g.dart';

/// A cover of the cover library, which records can use and which is the
/// default of uploaded records without cover matching its criteria.
@JsonSerializable(createToJson: false)
class Cover {
  /// Id of the cover or null for a new one.
  final String? coverId;

  /// Name of the file of the image.
  final String fileName;

  /// Name of the cover or null, if it has none.
  String? name;

  /// Album or title of a record with the cover or null.
  final String? description;

  /// Number of records with the cover.
  final int records;

  /// Genres the cover is the default of.
  @JsonKey(defaultValue: [])
  final List<Genre> genres;

  /// Artists the cover is the default of.
  @JsonKey(defaultValue: [])
  final List<Artist> artists;

  /// Albums the cover is the default of.
  @JsonKey(defaultValue: [])
  final List<Album> albums;

  /// Whether the cover is not used and can be deleted.
  final bool isDeletable;

  /// Initializes the model.
  Cover({
    this.coverId,
    this.fileName = '',
    this.name,
    this.description,
    this.records = 0,
    List<Genre>? genres,
    List<Artist>? artists,
    List<Album>? albums,
    this.isDeletable = false,
  }) : genres = genres ?? [],
       artists = artists ?? [],
       albums = albums ?? [];

  /// Converts a json object/map to the model.
  factory Cover.fromJson(Map<String, dynamic> json) => _$CoverFromJson(json);

  /// Whether the cover is assigned to uploaded records automatically.
  bool get isDefault =>
      genres.isNotEmpty || artists.isNotEmpty || albums.isNotEmpty;

  /// Converts the cover to the request expected by the server.
  Map<String, dynamic> toRequest() => {
    'name': name?.trim() ?? '',
    'genres': [for (var genre in genres) genre.genreId],
    'artists': [for (var artist in artists) artist.artistId],
    'albums': [for (var album in albums) album.albumId],
  };
}
