/// Selectable ranges of the statistics period.
enum StatisticsRange {
  /// The last 7 days.
  week(7),

  /// The last 30 days.
  month(30),

  /// The last 90 days.
  quarter(90),

  /// The last 365 days.
  year(365),

  /// A range of days chosen by the admin.
  custom(null),

  /// The years, whose yearly counters are kept.
  years(null);

  /// Number of days of the range, null if the range is not a number of days.
  final int? days;

  const StatisticsRange(this.days);
}
