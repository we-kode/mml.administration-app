import 'package:json_annotation/json_annotation.dart';

part 'statistics_timeline_point.g.dart';

/// Counters of one day or, in yearly periods, of one year.
@JsonSerializable(createToJson: false)
class StatisticsTimelinePoint {
  /// The day or the first day of the year.
  final DateTime date;

  /// Number of plays of records.
  final int plays;

  /// Listened time in seconds.
  final int listenedSeconds;

  /// Different listeners of the day or the average per day of the year.
  final double activeListeners;

  /// Different livestream listeners of the day or the average per day of the
  /// year with livestream listeners.
  final double livestreamListeners;

  /// Initializes the model.
  StatisticsTimelinePoint({
    required this.date,
    this.plays = 0,
    this.listenedSeconds = 0,
    this.activeListeners = 0,
    this.livestreamListeners = 0,
  });

  /// Converts a json object/map to the model.
  factory StatisticsTimelinePoint.fromJson(Map<String, dynamic> json) =>
      _$StatisticsTimelinePointFromJson(json);
}
