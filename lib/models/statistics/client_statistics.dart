import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/statistics/client_statistics_day.dart';

part 'client_statistics.g.dart';

/// Statistics of the registered clients.
@JsonSerializable(createToJson: false)
class ClientStatistics {
  /// Number of registered clients.
  @JsonKey(defaultValue: 0)
  final int total;

  /// Number of clients, which used the app within [activeDays] days.
  @JsonKey(defaultValue: 0)
  final int active;

  /// Number of days, within a client has to use the app to be active.
  @JsonKey(defaultValue: 30)
  final int activeDays;

  /// First day, on which deletions and activities were counted, or null.
  final DateTime? countedSince;

  /// Number of registered clients on iOS or iPadOS, 0 for servers, which do
  /// not count them.
  @JsonKey(defaultValue: 0)
  final int ios;

  /// Number of registered clients on Android, 0 for servers, which do not
  /// count them.
  @JsonKey(defaultValue: 0)
  final int android;

  /// Number of registered clients, which report their plays, or null for
  /// servers, which do not count them.
  final int? sharingStatistics;

  /// Share of the registered clients, which report their plays, between 0
  /// and 1 or null, if it is not known.
  double? get sharingShare => sharingStatistics == null || total == 0
      ? null
      : (sharingStatistics! / total).clamp(0, 1).toDouble();

  /// Numbers of the clients per day of the period.
  @JsonKey(defaultValue: <ClientStatisticsDay>[])
  final List<ClientStatisticsDay> days;

  /// Initializes the statistics.
  const ClientStatistics({
    this.total = 0,
    this.active = 0,
    this.activeDays = 30,
    this.countedSince,
    this.days = const [],
    this.ios = 0,
    this.android = 0,
    this.sharingStatistics,
  });

  /// Number of clients registered in the period.
  int get registered => days.fold(0, (sum, day) => sum + day.registered);

  /// Number of clients deleted by an admin in the period.
  int get deletedByAdmin =>
      days.fold(0, (sum, day) => sum + day.deletedByAdmin);

  /// Number of clients, which removed their registration in the period.
  int get deletedByClient =>
      days.fold(0, (sum, day) => sum + day.deletedByClient);

  /// Returns the days, or summed up per year, if [yearly] is set. The total
  /// of a year is the total at its last day, the active clients are the
  /// average per day.
  List<ClientStatisticsDay> points({bool yearly = false}) {
    if (!yearly) {
      return days;
    }

    final years = <int, List<ClientStatisticsDay>>{};
    for (final day in days) {
      years.putIfAbsent(day.date.year, () => []).add(day);
    }

    return [
      for (final MapEntry(key: year, value: list) in years.entries)
        ClientStatisticsDay(
          date: DateTime(year),
          total: list.last.total,
          registered: list.fold(0, (sum, d) => sum + d.registered),
          deletedByAdmin: list.fold(0, (sum, d) => sum + d.deletedByAdmin),
          deletedByClient: list.fold(0, (sum, d) => sum + d.deletedByClient),
          active: (list.fold(0, (sum, d) => sum + d.active) / list.length)
              .round(),
        ),
    ];
  }

  /// Converts a json object/map to the model.
  factory ClientStatistics.fromJson(Map<String, dynamic> json) =>
      _$ClientStatisticsFromJson(json);
}
