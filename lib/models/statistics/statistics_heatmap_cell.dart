import 'package:json_annotation/json_annotation.dart';

part 'statistics_heatmap_cell.g.dart';

/// A cell of a listening heatmap.
@JsonSerializable(createToJson: false)
class StatisticsHeatmapCell {
  /// Row of the cell, see [HeatmapLayout].
  final int row;

  /// Column of the cell, see [HeatmapLayout].
  final int column;

  /// Number of plays.
  final int plays;

  /// Listened time in seconds.
  final int listenedSeconds;

  /// Average number of different listeners per hour or day of the cell.
  final double averageListeners;

  /// Average number of different livestream listeners per hour or day of the
  /// cell with livestream listeners.
  final double averageLivestreamListeners;

  /// Initializes the model.
  StatisticsHeatmapCell({
    required this.row,
    required this.column,
    this.plays = 0,
    this.listenedSeconds = 0,
    this.averageListeners = 0,
    this.averageLivestreamListeners = 0,
  });

  /// Converts a json object/map to the model.
  factory StatisticsHeatmapCell.fromJson(Map<String, dynamic> json) =>
      _$StatisticsHeatmapCellFromJson(json);
}
