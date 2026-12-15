import 'package:mml_admin/models/statistics/client_statistics_day.dart';

/// Statistics of the registered clients.
class ClientStatistics {
  /// Number of registered clients.
  final int total;

  /// Number of clients, which used the app within [activeDays] days.
  final int active;

  /// Number of days, within a client has to use the app to be active.
  final int activeDays;

  /// First day, on which deletions and activities were counted, or null.
  final DateTime? countedSince;

  /// Numbers of the clients per day of the period.
  final List<ClientStatisticsDay> days;

  /// Initializes the statistics.
  const ClientStatistics({
    this.total = 0,
    this.active = 0,
    this.activeDays = 30,
    this.countedSince,
    this.days = const [],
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
  factory ClientStatistics.fromJson(Map<String, dynamic> json) {
    final since = json['countedSince'] as String?;
    return ClientStatistics(
      total: (json['total'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 30,
      countedSince: since == null ? null : DateTime.parse(since),
      days: [
        for (final day in json['days'] as List? ?? [])
          ClientStatisticsDay.fromJson(day as Map<String, dynamic>),
      ],
    );
  }
}
