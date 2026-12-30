import 'package:json_annotation/json_annotation.dart';

part 'upload_defaults.g.dart';

/// Missing tags of a file, which the server adds after the upload.
@JsonSerializable(createToJson: false)
class UploadDefaults {
  /// Whether a cover of the library is the default of the record.
  final bool cover;

  /// Whether the AI creates a title.
  final bool title;

  /// Id of the default cover or null.
  final String? coverId;

  /// File name of the default cover or null.
  final String? coverFileName;

  /// Initializes the model.
  const UploadDefaults({
    this.cover = false,
    this.title = false,
    this.coverId,
    this.coverFileName,
  });

  /// Converts a json object/map to the model.
  factory UploadDefaults.fromJson(Map<String, dynamic> json) =>
      _$UploadDefaultsFromJson(json);
}
