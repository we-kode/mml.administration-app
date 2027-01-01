import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';

part 'statistics_summary.g.dart';

/// Key figures of a period and of the period before with the same length.
@JsonSerializable(createToJson: false)
class StatisticsSummary {
  /// Key figures of the requested period.
  final StatisticsKpis current;

  /// Key figures of the period before.
  final StatisticsKpis previous;

  /// Initializes the model.
  StatisticsSummary({required this.current, required this.previous});

  /// Converts a json object/map to the model.
  factory StatisticsSummary.fromJson(Map<String, dynamic> json) =>
      _$StatisticsSummaryFromJson(json);
}
