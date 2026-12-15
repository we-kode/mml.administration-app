/// Usage of one livestream in the statistics period.
class StatisticsLivestreamUsage {
  /// Id of the livestream.
  final String id;

  /// Name of the livestream or null, if it was deleted.
  final String? name;

  /// Most clients, who listened at the same time.
  final int peakListeners;

  /// Average clients, who listened at the same time, while it could be played.
  final double averageListeners;

  /// Share of the listening time over HLS instead of WebRTC.
  final double fallbackShare;

  /// Average number of different clients per day, on which it was started.
  final double averageClientsPerDay;

  /// Average minutes a client listened per day.
  final double averageMinutesPerClient;

  /// Share of the started time, in which it could be played.
  final double availability;

  /// Initializes the usage.
  const StatisticsLivestreamUsage({
    required this.id,
    this.name,
    this.peakListeners = 0,
    this.averageListeners = 0,
    this.fallbackShare = 0,
    this.averageClientsPerDay = 0,
    this.averageMinutesPerClient = 0,
    this.availability = 0,
  });

  /// Converts a json object/map to the model.
  factory StatisticsLivestreamUsage.fromJson(Map<String, dynamic> json) {
    double value(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return StatisticsLivestreamUsage(
      id: json['id'] as String,
      name: json['name'] as String?,
      peakListeners: (json['peakListeners'] as num?)?.toInt() ?? 0,
      averageListeners: value('averageListeners'),
      fallbackShare: value('fallbackShare'),
      averageClientsPerDay: value('averageClientsPerDay'),
      averageMinutesPerClient: value('averageMinutesPerClient'),
      availability: value('availability'),
    );
  }
}
