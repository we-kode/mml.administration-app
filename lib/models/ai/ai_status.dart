import 'package:json_annotation/json_annotation.dart';

part 'ai_status.g.dart';

/// Availability of the AI features of the server.
@JsonSerializable(createToJson: false)
class AiStatus {
  /// Whether the AI processing is enabled.
  final bool enabled;

  /// Whether the semantic search is available.
  final bool semanticSearch;

  /// Whether covers can be designed.
  final bool coverDesign;

  /// Whether the database supports the semantic search.
  final bool vectorStoreAvailable;

  /// Initializes the model.
  const AiStatus({
    required this.enabled,
    this.semanticSearch = false,
    this.coverDesign = false,
    this.vectorStoreAvailable = false,
  });

  /// Converts a json object/map to the model.
  factory AiStatus.fromJson(Map<String, dynamic> json) =>
      _$AiStatusFromJson(json);
}
