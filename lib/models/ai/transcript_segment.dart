import 'package:json_annotation/json_annotation.dart';

part 'transcript_segment.g.dart';

/// A part of the raw transcript with the time it is spoken in the record.
@JsonSerializable()
class TranscriptSegment {
  /// Seconds from the start of the record to the start of the part.
  final double start;

  /// Seconds from the start of the record to the end of the part.
  final double end;

  /// The spoken text.
  final String text;

  /// Initializes the part.
  TranscriptSegment({required this.start, required this.end, this.text = ''});

  /// Converts a json object/map to the model.
  factory TranscriptSegment.fromJson(Map<String, dynamic> json) =>
      _$TranscriptSegmentFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$TranscriptSegmentToJson(this);
}
