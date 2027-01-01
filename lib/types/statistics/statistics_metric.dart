/// Metrics the statistics are ranked or colored by.
enum StatisticsMetric {
  /// Number of plays.
  plays,

  /// Listened time.
  time,

  /// Average number of different listeners.
  listeners,

  /// Average number of different clients, which listened to livestreams. Only
  /// used for the course and the heatmap.
  livestreamListeners,

  /// Share of skipped plays. Only used to rank top lists.
  skipRate,
}
