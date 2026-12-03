/// Metrics the statistics are ranked or colored by.
enum StatisticsMetric {
  /// Number of plays.
  plays,

  /// Listened time.
  time,

  /// Average number of different listeners.
  listeners,

  /// Share of skipped plays. Only used to rank top lists.
  skipRate,
}
