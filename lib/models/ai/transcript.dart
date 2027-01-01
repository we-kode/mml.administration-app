import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/ai/transcript_segment.dart';

part 'transcript.g.dart';

/// The transcript of a record.
@JsonSerializable(includeIfNull: false)
class Transcript {
  /// The text as returned by the transcription.
  String rawText;

  /// The prepared text or null if the record was only transcribed.
  String? preparedText;

  /// Parts of the raw text with the times they are spoken. Empty if unknown
  /// or the raw text was edited.
  @JsonKey(includeToJson: false)
  final List<TranscriptSegment> segments;

  /// Name of the prompt the text was prepared with or null.
  @JsonKey(includeToJson: false)
  final String? prompt;

  /// Date of the last change by an admin or null.
  @JsonKey(includeToJson: false)
  final DateTime? editedAt;

  /// Initializes the model.
  Transcript({
    this.rawText = '',
    this.preparedText,
    this.prompt,
    this.editedAt,
    this.segments = const [],
  });

  /// Whether an admin changed the transcript.
  bool get isEdited => editedAt != null;

  /// Converts a json object/map to the model.
  factory Transcript.fromJson(Map<String, dynamic> json) =>
      _$TranscriptFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$TranscriptToJson(this);
}
