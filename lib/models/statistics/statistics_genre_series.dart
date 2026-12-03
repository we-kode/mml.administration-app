import 'package:json_annotation/json_annotation.dart';

part 'statistics_genre_series.g.dart';

/// Plays of one genre per week, month or year of a period.
@JsonSerializable(createToJson: false)
class StatisticsGenreSeries {
  /// Id of the genre.
  final String id;

  /// Name of the genre.
  final String name;

  /// Plays per week, month or year.
  final List<int> plays;

  /// Initializes the model.
  StatisticsGenreSeries({
    required this.id,
    required this.name,
    this.plays = const [],
  });

  /// Converts a json object/map to the model.
  factory StatisticsGenreSeries.fromJson(Map<String, dynamic> json) =>
      _$StatisticsGenreSeriesFromJson(json);
}
