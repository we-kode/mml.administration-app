import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';

part 'storage_status.g.dart';

/// Usage of the server storages and the threshold from which they should be
/// extended.
@JsonSerializable(createToJson: false)
class StorageStatus {
  /// The thresholds in percent an admin can choose.
  static const List<int> thresholdChoices = [50, 60, 70, 75, 80, 85, 90, 95];

  /// Threshold in percent used if the server sends none.
  static const int defaultThreshold = 90;

  /// Usage of each available storage.
  @JsonKey(defaultValue: <StorageUsage>[])
  final List<StorageUsage> storages;

  /// Usage in percent from which a storage should be extended.
  @JsonKey(defaultValue: defaultThreshold)
  final int warningThresholdPercent;

  /// Initializes the model.
  StorageStatus({
    required this.storages,
    this.warningThresholdPercent = defaultThreshold,
  });

  /// Storages whose usage reached the threshold.
  List<StorageUsage> get full => storages
      .where((storage) => storage.usedPercent >= warningThresholdPercent)
      .toList();

  /// Converts a json object/map to the model.
  factory StorageStatus.fromJson(Map<String, dynamic> json) =>
      _$StorageStatusFromJson(json);
}
