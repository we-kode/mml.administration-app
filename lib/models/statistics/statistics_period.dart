import 'package:intl/intl.dart';

/// The period statistics are evaluated for. In yearly periods whole years are
/// evaluated, including the summed counters of past years.
class StatisticsPeriod {
  /// First day of the period.
  final DateTime from;

  /// Last day of the period.
  final DateTime to;

  /// Whether whole years are evaluated.
  final bool yearly;

  /// Initializes the period.
  StatisticsPeriod(DateTime from, DateTime to, {this.yearly = false})
    : from = DateTime(from.year, from.month, from.day),
      to = DateTime(to.year, to.month, to.day);

  /// The last [days] days up to [today].
  factory StatisticsPeriod.lastDays(int days, DateTime today) =>
      StatisticsPeriod(today.subtract(Duration(days: days - 1)), today);

  /// The last [years] years up to the year of [today].
  factory StatisticsPeriod.lastYears(int years, DateTime today) =>
      StatisticsPeriod(
        DateTime(today.year - years + 1),
        DateTime(today.year, 12, 31),
        yearly: true,
      );

  /// Query parameters of the period for the server.
  Map<String, String> toQuery() {
    var format = DateFormat('yyyy-MM-dd');
    return {
      'from': format.format(from),
      'to': format.format(to),
      'yearly': yearly.toString(),
    };
  }

  /// Label of the period, e.g. "01.11.2026 – 30.11.2026" or "2022 – 2026".
  String label(String locale) {
    if (yearly) {
      return from.year == to.year
          ? '${from.year}'
          : '${from.year} – ${to.year}';
    }

    var format = DateFormat.yMd(locale);
    return from == to
        ? format.format(from)
        : '${format.format(from)} – ${format.format(to)}';
  }

  @override
  bool operator ==(Object other) =>
      other is StatisticsPeriod &&
      other.from == from &&
      other.to == to &&
      other.yearly == yearly;

  @override
  int get hashCode => Object.hash(from, to, yearly);
}
