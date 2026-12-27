import 'package:json_annotation/json_annotation.dart';

part 'ai_suggestions.g.dart';

/// The values the AI can suggest for a record.
@JsonSerializable(createToJson: false)
class AiSuggestions {
  /// Whether a title can be suggested.
  final bool title;

  /// Whether the languages can be detected.
  final bool language;

  /// Initializes the model.
  const AiSuggestions({this.title = false, this.language = false});

  /// Converts a json object/map to the model.
  factory AiSuggestions.fromJson(Map<String, dynamic> json) =>
      _$AiSuggestionsFromJson(json);
}
