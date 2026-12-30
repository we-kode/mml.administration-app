import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/types/ai/ai_prompt_mode.dart';

part 'ai_prompt_template.g.dart';

/// A prompt template, built-in or defined by an admin.
@JsonSerializable(includeIfNull: false)
class AiPromptTemplate {
  /// Id of the template or null for a new template.
  String? templateId;

  /// Name of the template.
  String name;

  /// The system prompt.
  String prompt;

  /// How the text is prepared, see [AiPromptMode].
  int mode;

  /// Whether the template is built-in and cannot be changed.
  @JsonKey(includeToJson: false)
  bool builtIn;

  /// Initializes the model.
  AiPromptTemplate({
    this.templateId,
    this.name = '',
    this.prompt = '',
    this.mode = AiPromptMode.format,
    this.builtIn = false,
  });

  /// Converts a json object/map to the model.
  factory AiPromptTemplate.fromJson(Map<String, dynamic> json) =>
      _$AiPromptTemplateFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$AiPromptTemplateToJson(this);
}
