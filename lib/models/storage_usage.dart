import 'package:json_annotation/json_annotation.dart';

part 'storage_usage.g.dart';

/// Usage of the filesystem a storage of the server lies on.
@JsonSerializable(createToJson: false)
class StorageUsage {
  /// Name of the storage that holds the records.
  static const String records = 'Records';

  /// Name of the storage that holds the server and database data.
  static const String data = 'Data';

  /// Name of the storage of the backup folder.
  static const String backup = 'Backup';

  /// Name of the storage.
  @JsonKey(defaultValue: '')
  final String name;

  /// Size of the filesystem in bytes.
  @JsonKey(defaultValue: 0)
  final int totalBytes;

  /// Used bytes of the filesystem.
  @JsonKey(defaultValue: 0)
  final int usedBytes;

  /// Used share of the filesystem in percent.
  @JsonKey(defaultValue: 0.0)
  final double usedPercent;

  /// Initializes the model.
  StorageUsage({
    required this.name,
    required this.totalBytes,
    required this.usedBytes,
    required this.usedPercent,
  });

  /// Converts a json object/map to the model.
  factory StorageUsage.fromJson(Map<String, dynamic> json) =>
      _$StorageUsageFromJson(json);
}
