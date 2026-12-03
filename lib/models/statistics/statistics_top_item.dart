import 'package:json_annotation/json_annotation.dart';

part 'statistics_top_item.g.dart';

/// An entry of a top list.
@JsonSerializable(createToJson: false)
class StatisticsTopItem {
  /// Id of the entry. Null for title groups and unknown or deleted entries.
  final String? id;

  /// Name of the entry or null, if it is unknown or was deleted.
  final String? name;

  /// Additional information like the artist of a record.
  final String? detail;

  /// Number of plays.
  final int plays;

  /// Number of plays, which reached the end of the record.
  final int completedPlays;

  /// Number of skipped plays.
  final int skips;

  /// Number of plays in the period before. Only set in trends.
  final int previousPlays;

  /// Listened time in seconds.
  final int listenedSeconds;

  /// Number of different records of the entry.
  final int variants;

  /// Initializes the model.
  StatisticsTopItem({
    this.id,
    this.name,
    this.detail,
    this.plays = 0,
    this.completedPlays = 0,
    this.skips = 0,
    this.previousPlays = 0,
    this.listenedSeconds = 0,
    this.variants = 0,
  });

  /// Converts a json object/map to the model.
  factory StatisticsTopItem.fromJson(Map<String, dynamic> json) =>
      _$StatisticsTopItemFromJson(json);

  /// Share of the skipped plays between 0 and 1.
  double get skipRate => plays == 0 ? 0 : skips / plays;
}
