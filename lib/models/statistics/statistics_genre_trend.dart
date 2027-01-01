import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';

part 'statistics_genre_trend.g.dart';

/// Plays of the most played genres per week, month or year of a period.
@JsonSerializable(createToJson: false)
class StatisticsGenreTrend {
  /// First day of each week, month or year.
  final List<DateTime> buckets;

  /// Plays of all records per week, month or year.
  final List<int> totals;

  /// The most played genres, the most played first.
  final List<StatisticsGenreSeries> genres;

  /// Initializes the model.
  StatisticsGenreTrend({
    this.buckets = const [],
    this.totals = const [],
    this.genres = const [],
  });

  /// Converts a json object/map to the model.
  factory StatisticsGenreTrend.fromJson(Map<String, dynamic> json) =>
      _$StatisticsGenreTrendFromJson(json);

  /// Share of the [genre] in the plays of the bucket at [index] between 0 and
  /// 1.
  double share(StatisticsGenreSeries genre, int index) =>
      totals[index] == 0 ? 0 : genre.plays[index] / totals[index];

  /// Share of the [genre] in all plays of the period between 0 and 1.
  double totalShare(StatisticsGenreSeries genre) {
    var total = totals.fold<int>(0, (sum, value) => sum + value);
    return total == 0
        ? 0
        : genre.plays.fold<int>(0, (sum, value) => sum + value) / total;
  }
}
