import 'package:intl/intl.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/types/statistics/genre_bucket.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';
import 'package:mml_admin/types/statistics/statistics_range.dart';

/// Translated labels and formatted values of the listening statistics.
extension StatisticsLabels on AppLocalizations {
  /// Returns the name of the [range].
  String range(StatisticsRange range) => switch (range) {
    StatisticsRange.custom => periodCustom,
    StatisticsRange.years => periodYears,
    _ => daysCount(range.days!),
  };

  /// Returns the name of the [dimension].
  String dimension(StatisticsDimension dimension) => switch (dimension) {
    StatisticsDimension.record => records,
    StatisticsDimension.artist => artists,
    StatisticsDimension.album => albums,
    StatisticsDimension.genre => genres,
    StatisticsDimension.language => languages,
    StatisticsDimension.titleGroup => similarTitles,
  };

  /// Returns the name of the [metric].
  String metric(StatisticsMetric metric) => switch (metric) {
    StatisticsMetric.plays => kpiPlays,
    StatisticsMetric.time => kpiListeningTime,
    StatisticsMetric.listeners => metricListeners,
    StatisticsMetric.livestreamListeners => metricLivestreamListeners,
    StatisticsMetric.skipRate => metricSkipRate,
  };

  /// Returns the name of the [bucket].
  String bucket(GenreBucket bucket) => switch (bucket) {
    GenreBucket.week => bucketWeek,
    GenreBucket.month => bucketMonth,
    GenreBucket.year => bucketYear,
  };

  /// Returns the format of the first days of the [bucket].
  DateFormat bucketFormat(GenreBucket bucket) => switch (bucket) {
    GenreBucket.week => DateFormat.yMd(localeName),
    GenreBucket.month => DateFormat.yMMM(localeName),
    GenreBucket.year => DateFormat.y(localeName),
  };

  /// Returns the name of the [layout].
  String layout(HeatmapLayout layout) => switch (layout) {
    HeatmapLayout.weekdayHour => layoutWeekdayHour,
    HeatmapLayout.monthWeekday => layoutMonthWeekday,
    HeatmapLayout.yearMonth => layoutYearMonth,
  };

  /// Returns the name of the entry or a hint, if it is unknown or deleted.
  String itemName(StatisticsTopItem item) => item.name ?? deletedEntry;

  /// Formats a duration of [seconds], e.g. "12 h 5 min" or "3:07 min".
  String duration(num seconds) {
    var total = seconds.round();
    if (total >= 3600) {
      return durationHoursMinutes(total ~/ 3600, '${total % 3600 ~/ 60}');
    }

    return durationMinutesSeconds(
      '${total ~/ 60}',
      (total % 60).toString().padLeft(2, '0'),
    );
  }

  /// Formats a number with the separators of the language.
  String number(num value, {int decimals = 0}) =>
      NumberFormat.decimalPatternDigits(
        locale: localeName,
        decimalDigits: decimals,
      ).format(value);

  /// Formats [seconds] like [duration], but times from 100 hours on as days,
  /// so long times fit into tiles and tables.
  String shortDuration(num seconds) {
    var total = seconds.round();
    if (total < 100 * 3600) {
      return duration(total);
    }

    var days = total / 86400;
    return durationDaysDecimal(number(days, decimals: days < 10 ? 1 : 0));
  }

  /// Formats [value] like [number], but from 100 000 on compact, e.g. 123K.
  String shortNumber(num value) => value.abs() >= 100000
      ? NumberFormat.compact(locale: localeName).format(value)
      : number(value);

  /// Formats a share between 0 and 1 as percent.
  String percent(double share) =>
      NumberFormat.percentPattern(localeName).format(share);

  /// Formats the share of the [value] in the [total] as percent, below 10 %
  /// with one decimal, e.g. of plays, whose absolute number is not known.
  String shareOf(num value, num total) {
    var share = total == 0 ? 0 : value / total;
    return (NumberFormat.percentPattern(
      localeName,
    )..maximumFractionDigits = share < 0.1 ? 1 : 0).format(share);
  }

  /// Formats the change of an entry of the trends in percent or names it new.
  String trend(StatisticsTopItem item) =>
      change(item.plays, item.previousPlays) ?? trendNew;

  /// Explains, that the plays only come from devices sharing them. Contains
  /// the [share] of these devices, if it is known.
  String sharedHint(double? share) => share == null
      ? statisticsSharedUnknown
      : statisticsShared(percent(share));

  /// Formats the change from [previous] to [current] in percent with sign, or
  /// returns null, if there is nothing to compare with.
  String? change(num current, num previous) {
    if (previous == 0) {
      return null;
    }

    var share = (current - previous) / previous;
    return '${share >= 0 ? '+' : ''}${percent(share)}';
  }

  /// Returns the label of a heatmap [row] of the [layout].
  String heatmapRow(HeatmapLayout layout, int row) => switch (layout) {
    HeatmapLayout.weekdayHour => _weekday(row),
    HeatmapLayout.monthWeekday => _month(row),
    HeatmapLayout.yearMonth => '$row',
  };

  /// Returns the label of a heatmap [column] of the [layout].
  String heatmapColumn(HeatmapLayout layout, int column) => switch (layout) {
    HeatmapLayout.weekdayHour => '$column',
    HeatmapLayout.monthWeekday => _weekday(column),
    HeatmapLayout.yearMonth => _month(column),
  };

  /// Returns the written out name of a heatmap cell, e.g. "Wednesday,
  /// 06:00 – 07:00", "March, Wednesday" or "December 2026".
  String heatmapCellName(
    HeatmapLayout layout,
    int row,
    int column,
  ) => switch (layout) {
    HeatmapLayout.weekdayHour =>
      '${_weekday(row, full: true)}, ${_hour(column)} – ${_hour(column + 1)}',
    HeatmapLayout.monthWeekday =>
      '${_month(row, full: true)}, ${_weekday(column, full: true)}',
    HeatmapLayout.yearMonth => '${_month(column, full: true)} $row',
  };

  /// Formats an average number of listeners as whole number.
  String listeners(num average) => number(average.round());

  // 2023-01-01 was a sunday, the weekdays of the server start with sunday.
  String _weekday(int weekday, {bool full = false}) =>
      (full ? DateFormat.EEEE(localeName) : DateFormat.E(localeName)).format(
        DateTime(2023, 1, 1 + weekday),
      );

  String _month(int month, {bool full = false}) =>
      (full ? DateFormat.MMMM(localeName) : DateFormat.MMM(localeName)).format(
        DateTime(2023, month),
      );

  String _hour(int hour) => '${(hour % 24).toString().padLeft(2, '0')}:00';
}
