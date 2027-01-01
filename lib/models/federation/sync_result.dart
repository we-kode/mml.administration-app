import 'package:json_annotation/json_annotation.dart';

part 'sync_result.g.dart';

/// Result of a manual synchronization.
@JsonSerializable(createToJson: false)
class SyncResult {
  /// Count of transfers queued for partners.
  @JsonKey(defaultValue: 0)
  final int queued;

  /// Count of records skipped, because they are received from a partner,
  /// already sent or match no rule.
  @JsonKey(defaultValue: 0)
  final int skipped;

  /// Initializes the model.
  const SyncResult(this.queued, this.skipped);

  /// Converts a json object/map to the model.
  factory SyncResult.fromJson(Map<String, dynamic> json) =>
      _$SyncResultFromJson(json);
}
