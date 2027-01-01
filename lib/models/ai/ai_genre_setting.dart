import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/types/ai/ai_prompt_mode.dart';
import 'package:mml_admin/types/ai/ai_title_mode.dart';

part 'ai_genre_setting.g.dart';

/// The AI processing of the records of one genre or of the records without
/// genre.
@JsonSerializable()
class AiGenreSetting {
  /// The genre or null for the records without genre.
  String? genreId;

  /// Name of the genre or null for the records without genre.
  @JsonKey(includeToJson: false)
  String? genreName;

  /// Whether the records are transcribed.
  bool transcribe;

  /// The template the text is prepared with or null.
  String? templateId;

  /// The custom prompt, used if no template is set.
  String? customPrompt;

  /// How the text is prepared with the custom prompt, see [AiPromptMode].
  int customMode;

  /// What the titles of the records are created from, see [AiTitleMode], or
  /// null if the server does not support it.
  @JsonKey(includeIfNull: false)
  int? titleMode;

  /// Initializes the model.
  AiGenreSetting({
    this.genreId,
    this.genreName,
    this.transcribe = false,
    this.templateId,
    this.customPrompt,
    this.customMode = AiPromptMode.format,
    this.titleMode,
  });

  /// Whether the text is prepared after the transcription.
  bool get prepares =>
      templateId != null || (customPrompt?.trim().isNotEmpty ?? false);

  /// Converts a json object/map to the model.
  factory AiGenreSetting.fromJson(Map<String, dynamic> json) =>
      _$AiGenreSettingFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$AiGenreSettingToJson(this);
}
