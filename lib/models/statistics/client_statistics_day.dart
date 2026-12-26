import 'package:json_annotation/json_annotation.dart';

part 'client_statistics_day.g.dart';

/// Number of the registered clients on a day or, aggregated, in a year.
@JsonSerializable(createToJson: false)
class ClientStatisticsDay {
  /// The day or the first day of the year.
  @JsonKey(name: 'day')
  final DateTime date;

  /// Number of registered clients at the end of the day.
  @JsonKey(defaultValue: 0)
  final int total;

  /// Number of clients registered on the day.
  @JsonKey(defaultValue: 0)
  final int registered;

  /// Number of clients deleted by an admin on the day.
  @JsonKey(defaultValue: 0)
  final int deletedByAdmin;

  /// Number of clients, which removed their registration on the day.
  @JsonKey(defaultValue: 0)
  final int deletedByClient;

  /// Number of clients, which used the app on the day.
  @JsonKey(defaultValue: 0)
  final int active;

  /// Initializes the day.
  const ClientStatisticsDay({
    required this.date,
    this.total = 0,
    this.registered = 0,
    this.deletedByAdmin = 0,
    this.deletedByClient = 0,
    this.active = 0,
  });

  /// Number of deleted clients.
  int get deleted => deletedByAdmin + deletedByClient;

  /// Converts a json object/map to the model.
  factory ClientStatisticsDay.fromJson(Map<String, dynamic> json) =>
      _$ClientStatisticsDayFromJson(json);
}
