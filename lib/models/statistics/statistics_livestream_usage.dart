import 'package:json_annotation/json_annotation.dart';

part 'statistics_livestream_usage.g.dart';

/// Usage of one livestream in the statistics period.
@JsonSerializable(createToJson: false)
class StatisticsLivestreamUsage {
  /// Id of the livestream.
  final String id;

  /// Name of the livestream or null, if it was deleted.
  final String? name;

  /// Most clients, who listened at the same time.
  @JsonKey(defaultValue: 0)
  final int peakListeners;

  /// Average clients, who listened at the same time, while it could be played.
  @JsonKey(defaultValue: 0.0)
  final double averageListeners;

  /// Share of the listening time over HLS instead of WebRTC.
  @JsonKey(defaultValue: 0.0)
  final double fallbackShare;

  /// Average number of different clients per day, on which it was started.
  @JsonKey(defaultValue: 0.0)
  final double averageClientsPerDay;

  /// Average minutes a client listened per day.
  @JsonKey(defaultValue: 0.0)
  final double averageMinutesPerClient;

  /// Share of the started time, in which it could be played.
  @JsonKey(defaultValue: 0.0)
  final double availability;

  /// Initializes the usage.
  const StatisticsLivestreamUsage({
    required this.id,
    this.name,
    this.peakListeners = 0,
    this.averageListeners = 0,
    this.fallbackShare = 0,
    this.averageClientsPerDay = 0,
    this.averageMinutesPerClient = 0,
    this.availability = 0,
  });

  /// Converts a json object/map to the model.
  factory StatisticsLivestreamUsage.fromJson(Map<String, dynamic> json) =>
      _$StatisticsLivestreamUsageFromJson(json);
}
