import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';

part 'transfer_progress.g.dart';

/// The progress of a transfer of a record between this instance and a
/// partner.
@JsonSerializable(createToJson: false)
class TransferProgress {
  /// The audit log entry of the transfer if available.
  final String? entryId;

  /// The id of the local record if available.
  final String? recordId;

  /// The instance name of the partner.
  @JsonKey(defaultValue: '')
  final String instance;

  /// Whether the record is sent or received, see [SyncDirection].
  @JsonKey(defaultValue: 0)
  final int direction;

  /// The number of transferred bytes.
  @JsonKey(defaultValue: 0)
  final int transferred;

  /// The size of the file in bytes.
  @JsonKey(defaultValue: 0)
  final int size;

  /// Initializes the model.
  const TransferProgress({
    required this.instance,
    required this.direction,
    required this.transferred,
    required this.size,
    this.entryId,
    this.recordId,
  });

  /// Converts a json object/map to the model.
  factory TransferProgress.fromJson(Map<String, dynamic> json) =>
      _$TransferProgressFromJson(json);

  /// The transferred part between 0 and 1.
  double get fraction => transferFraction(transferred, size) ?? 0;
}

/// Returns the transferred part between 0 and 1 of [transferred] bytes of
/// [size] bytes or null if the size is not known yet.
double? transferFraction(int? transferred, int? size) =>
    size == null || size <= 0 ? null : ((transferred ?? 0) / size).clamp(0, 1);
