import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';

part 'statistics_trends.g.dart';

/// Entries whose plays changed most compared to the period before.
@JsonSerializable(createToJson: false)
class StatisticsTrends {
  /// Entries with more plays than before, the largest increase first.
  final List<StatisticsTopItem> rising;

  /// Entries with fewer plays than before, the largest decrease first.
  final List<StatisticsTopItem> falling;

  /// Initializes the model.
  StatisticsTrends({this.rising = const [], this.falling = const []});

  /// Converts a json object/map to the model.
  factory StatisticsTrends.fromJson(Map<String, dynamic> json) =>
      _$StatisticsTrendsFromJson(json);
}
