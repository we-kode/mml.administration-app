import 'package:mml_admin/models/livestreams/livestream_ingest.dart';

/// Paths, at which the server plays livestreams and receives encoders.
class LivestreamCapabilities {
  /// Path for WHEP, {id} is the id of the livestream.
  final String whep;

  /// Ways, on which encoders send, or null if the server does not tell them.
  final LivestreamIngest? ingest;

  /// Initializes the capabilities.
  const LivestreamCapabilities({required this.whep, this.ingest});

  /// Converts a json object/map to the model.
  factory LivestreamCapabilities.fromJson(Map<String, dynamic> json) =>
      LivestreamCapabilities(
        whep: json['whep'] as String,
        ingest: json['ingest'] is Map<String, dynamic>
            ? LivestreamIngest.fromJson(json['ingest'])
            : null,
      );

  /// Returns the address of [path] of the livestream [id] at [server].
  static Uri address(String server, String path, String id) =>
      Uri.parse('https://$server${path.replaceAll('{id}', id)}');
}
