import 'package:json_annotation/json_annotation.dart';

part 'statistics_kpis.g.dart';

/// Key figures of the listening statistics in a period.
@JsonSerializable(createToJson: false)
class StatisticsKpis {
  /// Number of plays of records.
  final int plays;

  /// Number of plays, which reached the end of the record.
  final int completedPlays;

  /// Number of skipped plays.
  final int skips;

  /// Listened time of records in seconds.
  final int listenedSeconds;

  /// Listened time of livestreams in seconds, sampled once per minute by the
  /// server.
  final int livestreamSeconds;

  /// Number of different records played.
  final int distinctRecords;

  /// Number of records currently available.
  final int catalogueRecords;

  /// Average number of different listeners per day with plays.
  final double averageActiveListeners;

  /// Number of plays of the ten most played records.
  final int topTenPlays;

  /// Number of records played for the first time, or null if no statistics
  /// exist before the period.
  final int? discoveredRecords;

  /// Initializes the model.
  StatisticsKpis({
    this.plays = 0,
    this.completedPlays = 0,
    this.skips = 0,
    this.listenedSeconds = 0,
    this.livestreamSeconds = 0,
    this.distinctRecords = 0,
    this.catalogueRecords = 0,
    this.averageActiveListeners = 0,
    this.topTenPlays = 0,
    this.discoveredRecords,
  });

  /// Converts a json object/map to the model.
  factory StatisticsKpis.fromJson(Map<String, dynamic> json) =>
      _$StatisticsKpisFromJson(json);

  /// Average listened time per play in seconds.
  double get averageSeconds => plays == 0 ? 0 : listenedSeconds / plays;

  /// Share of the plays, which reached the end, between 0 and 1.
  double get completionRate => plays == 0 ? 0 : completedPlays / plays;

  /// Number of plays, which were stopped before the end without skipping.
  int get abortedPlays =>
      (plays - completedPlays - skips).clamp(0, plays).toInt();

  /// Share of the skipped plays between 0 and 1.
  double get skipRate => plays == 0 ? 0 : skips / plays;

  /// Share of the plays of the ten most played records between 0 and 1.
  double get topTenShare => plays == 0 ? 0 : topTenPlays / plays;

  /// Share of the played records, which were played for the first time,
  /// between 0 and 1 or null, if no statistics exist before the period.
  double? get discoveredShare => discoveredRecords == null
      ? null
      : distinctRecords == 0
      ? 0
      : (discoveredRecords! / distinctRecords).clamp(0, 1).toDouble();

  /// Share of the available records played at least once between 0 and 1.
  double get coverage => catalogueRecords == 0
      ? 0
      : (distinctRecords / catalogueRecords).clamp(0, 1).toDouble();
}
