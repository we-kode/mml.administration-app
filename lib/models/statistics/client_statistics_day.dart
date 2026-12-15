/// Number of the registered clients on a day or, aggregated, in a year.
class ClientStatisticsDay {
  /// The day or the first day of the year.
  final DateTime date;

  /// Number of registered clients at the end of the day.
  final int total;

  /// Number of clients registered on the day.
  final int registered;

  /// Number of clients deleted by an admin on the day.
  final int deletedByAdmin;

  /// Number of clients, which removed their registration on the day.
  final int deletedByClient;

  /// Number of clients, which used the app on the day.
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
  factory ClientStatisticsDay.fromJson(Map<String, dynamic> json) {
    int value(String key) => (json[key] as num?)?.toInt() ?? 0;
    return ClientStatisticsDay(
      date: DateTime.parse(json['day'] as String),
      total: value('total'),
      registered: value('registered'),
      deletedByAdmin: value('deletedByAdmin'),
      deletedByClient: value('deletedByClient'),
      active: value('active'),
    );
  }
}
