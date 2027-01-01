import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme;
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/services/statistics/statistics_pdf.dart';
import 'package:mml_admin/services/statistics/statistics_rows.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';

/// Creates CSV and PDF reports of the listening statistics. Values, which only
/// devices sharing their statistics report, are exported as shares.
class StatisticsExport {
  final AppLocalizations _locales;
  final StatisticsRows _rows;

  /// Initializes the export with the language of the report.
  StatisticsExport(this._locales) : _rows = StatisticsRows(_locales);

  /// Creates the PDF of the [report] in a background isolate, so the app does
  /// not freeze. Only the [locales], the [report] and the [colors] are sent
  /// to the isolate.
  static Future<Uint8List> pdfInBackground(
    AppLocalizations locales,
    StatisticsReport report,
    ColorScheme colors,
  ) => Isolate.run(() async {
    await initializeDateFormatting(locales.localeName);
    return StatisticsPdf(locales).create(report, colors);
  });

  /// Returns the rows of the report: key figures, top lists, trends, newly
  /// discovered records, genre shares, heatmap and timeline, each section
  /// separated by an empty row.
  List<List<String>> rows(StatisticsReport report) {
    var l = _locales;
    var current = report.summary.current;
    var previous = report.summary.previous;
    var (cellPlays, cellSeconds) = _highest([
      for (var c in report.heatmap) (c.plays, c.listenedSeconds),
    ]);
    var (pointPlays, pointSeconds) = _highest([
      for (var p in report.timeline) (p.plays, p.listenedSeconds),
    ]);
    return [
      [l.statistics, report.period.label(l.localeName)],
      [l.sharedHint(report.sharingShare)],
      [],
      ['', l.periodCustom, l.comparedToPrevious('').trim()],
      for (var (label, value, before) in _rows.kpis(current, previous))
        [label, value, before],
      for (var dimension in StatisticsDimension.values) ...[
        [],
        [l.dimension(dimension), l.kpiPlays, l.kpiListeningTime],
        for (var item in report.tops[dimension]!) _rows.topRow(item, current),
      ],
      for (var (title, items) in [
        (l.trendsRising, report.trends.rising),
        (l.trendsFalling, report.trends.falling),
      ]) ...[
        [],
        [
          '$title · ${l.dimension(report.trendDimension)}',
          l.comparedToPrevious('').trim(),
        ],
        for (var item in items) [_rows.name(item), l.trend(item)],
      ],
      [],
      [l.discoveredTitle, l.kpiPlays, l.kpiListeningTime],
      for (var item in report.discovered) _rows.topRow(item, current),
      [],
      [
        l.genreTrendTitle,
        for (var date in report.genres.buckets)
          date.toIso8601String().substring(0, 10),
      ],
      for (var genre in report.genres.genres)
        [
          genre.name,
          for (var i = 0; i < report.genres.buckets.length; i++)
            l.percent(report.genres.share(genre, i)),
        ],
      [],
      [
        l.layout(report.layout),
        l.kpiPlays,
        l.kpiListeningTime,
        l.metricListeners,
        l.metricLivestreamListeners,
      ],
      for (var cell in report.heatmap)
        [
          l.heatmapCellName(report.layout, cell.row, cell.column),
          l.shareOf(cell.plays, cellPlays),
          l.shareOf(cell.listenedSeconds, cellSeconds),
          l.listeners(cell.averageListeners),
          l.listeners(cell.averageLivestreamListeners),
        ],
      if (report.livestreams.isNotEmpty) ...[
        [],
        _rows.livestreamHeader(),
        for (var usage in report.livestreams) _rows.livestreamRow(usage),
      ],
      [],
      [
        l.timeline,
        l.kpiPlays,
        l.kpiListeningTime,
        l.metricListeners,
        l.metricLivestreamListeners,
      ],
      for (var point in report.timeline)
        [
          report.period.yearly
              ? '${point.date.year}'
              : point.date.toIso8601String().substring(0, 10),
          l.shareOf(point.plays, pointPlays),
          l.shareOf(point.listenedSeconds, pointSeconds),
          l.listeners(point.activeListeners),
          l.listeners(point.livestreamListeners),
        ],
    ];
  }

  /// Returns the report as CSV separated by semicolons with a byte order mark,
  /// so spreadsheet programs like Excel open it directly.
  Uint8List csv(StatisticsReport report) {
    String quote(String value) => '"${value.replaceAll('"', '""')}"';
    var text = rows(report).map((row) => row.map(quote).join(';')).join('\r\n');
    return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(text)]);
  }

  // highest plays and highest listening time of the values
  static (int, int) _highest(List<(int, int)> values) => (
    values.fold(0, (max, v) => v.$1 > max ? v.$1 : max),
    values.fold(0, (max, v) => v.$2 > max ? v.$2 : max),
  );
}
