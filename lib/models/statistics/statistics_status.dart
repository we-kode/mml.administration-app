import 'package:json_annotation/json_annotation.dart';

part 'statistics_status.g.dart';

/// State and settings of the listening statistics of the server.
@JsonSerializable(createToJson: false)
class StatisticsStatus {
  /// Selectable retentions of the daily counters in days.
  static const List<int> retentionDayChoices = [90, 180, 365, 400, 800];

  /// Selectable retentions of the yearly counters in years.
  static const List<int> yearChoices = [1, 2, 3, 5, 10];

  /// Whether plays are recorded.
  final bool enabled;

  /// Days the daily counters are kept.
  final int retentionDays;

  /// Years the yearly counters are kept.
  final int years;

  /// First day with daily counters or null, if none exist.
  final DateTime? firstDay;

  /// First year with counters or null, if none exist.
  final int? firstYear;

  /// Initializes the model.
  StatisticsStatus({
    required this.enabled,
    required this.retentionDays,
    required this.years,
    this.firstDay,
    this.firstYear,
  });

  /// Converts a json object/map to the model.
  factory StatisticsStatus.fromJson(Map<String, dynamic> json) =>
      _$StatisticsStatusFromJson(json);
}
