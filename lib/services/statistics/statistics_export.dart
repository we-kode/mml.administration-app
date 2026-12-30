import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Color, ColorScheme;
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Creates CSV and PDF reports of the listening statistics. Values, which only
/// devices sharing their statistics report, are exported as shares.
class StatisticsExport {
  /// System fonts with latin and cyrillic letters, which are embedded into the
  /// PDF if available. Otherwise the standard font without cyrillic letters is
  /// used.
  static const List<String> fontCandidates = [
    'C:/Windows/Fonts/arial.ttf',
    '/System/Library/Fonts/Supplemental/Arial.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/TTF/DejaVuSans.ttf',
  ];

  final AppLocalizations _locales;

  /// Initializes the export with the language of the report.
  StatisticsExport(this._locales);

  /// Creates the PDF of the [report] in a background isolate, so the app does
  /// not freeze. Only the [locales], the [report] and the [colors] are sent
  /// to the isolate.
  static Future<Uint8List> pdfInBackground(
    AppLocalizations locales,
    StatisticsReport report,
    ColorScheme colors,
  ) => Isolate.run(() async {
    await initializeDateFormatting(locales.localeName);
    return StatisticsExport(locales).pdf(report, colors);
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
      for (var (label, value, before) in _kpis(current, previous))
        [label, value, before],
      for (var dimension in StatisticsDimension.values) ...[
        [],
        [l.dimension(dimension), l.kpiPlays, l.kpiListeningTime],
        for (var item in report.tops[dimension]!) _topRow(item, current),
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
        for (var item in items) [_name(item), l.trend(item)],
      ],
      [],
      [l.discoveredTitle, l.kpiPlays, l.kpiListeningTime],
      for (var item in report.discovered) _topRow(item, current),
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
        _livestreamHeader(),
        for (var usage in report.livestreams) _livestreamRow(usage),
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

  /// Returns the report as PDF with the key figures, the timeline as chart and
  /// the top lists as tables. Colors are taken from the [colors] of the light
  /// theme.
  Future<Uint8List> pdf(StatisticsReport report, ColorScheme colors) async {
    var l = _locales;
    var font = await loadFont();
    PdfColor color(Color c) => PdfColor.fromInt(c.toARGB32());
    var document = pw.Document(
      theme: font == null
          ? null
          : pw.ThemeData.withFont(base: font, bold: font),
    );
    var primary = color(colors.primary);
    var muted = color(colors.onSurfaceVariant);
    var headerFill = color(colors.surfaceContainerHigh);
    var points = report.timeline;
    var maxPlays = points.fold<int>(
      0,
      (max, p) => p.plays > max ? p.plays : max,
    );

    pw.Widget table(List<String> header, List<List<String>> data) =>
        pw.TableHelper.fromTextArray(
          headers: header,
          data: data,
          headerDecoration: pw.BoxDecoration(color: headerFill),
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 9,
          ),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellAlignments: {
            1: pw.Alignment.centerRight,
            2: pw.Alignment.centerRight,
          },
          border: null,
        );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            l.statistics,
            style: pw.TextStyle(fontSize: 20, color: primary),
          ),
          pw.Text(
            report.period.label(l.localeName),
            style: pw.TextStyle(color: muted),
          ),
          pw.Text(
            l.statisticsPrivacy,
            style: pw.TextStyle(color: muted, fontSize: 8),
          ),
          pw.Text(
            l.sharedHint(report.sharingShare),
            style: pw.TextStyle(color: muted, fontSize: 8),
          ),
          pw.SizedBox(height: 12),
          table(
            ['', l.periodCustom, l.comparedToPrevious('').trim()],
            [
              for (var (label, value, before) in _kpis(
                report.summary.current,
                report.summary.previous,
              ))
                [label, value, before],
            ],
          ),
          if (points.length > 1 && maxPlays > 0) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              '${l.timeline} · ${l.kpiPlays}',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 6),
            pw.SizedBox(
              height: 140,
              child: pw.Chart(
                grid: pw.CartesianGrid(
                  xAxis: pw.FixedAxis.fromStrings(
                    [
                      for (var p in points)
                        report.period.yearly
                            ? '${p.date.year}'
                            : '${p.date.day}.${p.date.month}.',
                    ],
                    marginStart: 10,
                    marginEnd: 10,
                    textStyle: pw.TextStyle(fontSize: 6, color: muted),
                  ),
                  yAxis: pw.FixedAxis(
                    [for (var i = 0; i <= 4; i++) i / 4],
                    format: (value) => l.percent(value.toDouble()),
                    divisions: true,
                    textStyle: pw.TextStyle(fontSize: 6, color: muted),
                  ),
                ),
                datasets: [
                  pw.LineDataSet(
                    color: primary,
                    lineWidth: 1.5,
                    drawPoints: false,
                    data: [
                      for (var i = 0; i < points.length; i++)
                        pw.PointChartValue(
                          i.toDouble(),
                          points[i].plays / maxPlays,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          for (var dimension in StatisticsDimension.values)
            if (report.tops[dimension]!.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              pw.Text(
                l.dimension(dimension),
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 6),
              table(
                [l.topLists, l.kpiPlays, l.kpiListeningTime],
                [
                  for (var item in report.tops[dimension]!)
                    _topRow(item, report.summary.current),
                ],
              ),
            ],
          for (var (title, items) in [
            (l.trendsRising, report.trends.rising),
            (l.trendsFalling, report.trends.falling),
          ])
            if (items.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              pw.Text(
                '$title · ${l.dimension(report.trendDimension)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 6),
              table(
                [l.trendsTitle, l.comparedToPrevious('').trim()],
                [
                  for (var item in items) [_name(item), l.trend(item)],
                ],
              ),
            ],
          if (report.discovered.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(l.discoveredTitle, style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 6),
            table(
              [l.discoveredTitle, l.kpiPlays, l.kpiListeningTime],
              [
                for (var item in report.discovered)
                  _topRow(item, report.summary.current),
              ],
            ),
          ],
          if (report.livestreams.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              l.statisticsLivestreams,
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 6),
            table(_livestreamHeader(), [
              for (var usage in report.livestreams) _livestreamRow(usage),
            ]),
          ],
          if (report.genres.genres.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(l.genreTrendTitle, style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 6),
            table(
              [l.genres, l.kpiPlays],
              [
                for (var genre in report.genres.genres)
                  [genre.name, l.percent(report.genres.totalShare(genre))],
              ],
            ),
          ],
        ],
      ),
    );
    return document.save();
  }

  // name, share of the plays and share of the listening time of the period
  List<String> _topRow(StatisticsTopItem item, StatisticsKpis total) => [
    _name(item),
    _locales.shareOf(item.plays, total.plays),
    _locales.shareOf(item.listenedSeconds, total.listenedSeconds),
  ];

  // highest plays and highest listening time of the values
  static (int, int) _highest(List<(int, int)> values) => (
    values.fold(0, (max, v) => v.$1 > max ? v.$1 : max),
    values.fold(0, (max, v) => v.$2 > max ? v.$2 : max),
  );

  List<String> _livestreamHeader() => [
    _locales.displayName,
    _locales.livestreamPeak,
    _locales.livestreamAverageListeners,
    _locales.livestreamClientsPerDay,
    _locales.livestreamTimePerClient,
    _locales.livestreamHlsShare,
    _locales.livestreamAvailability,
  ];

  List<String> _livestreamRow(StatisticsLivestreamUsage usage) => [
    usage.name ?? _locales.livestreamDeleted,
    _locales.number(usage.peakListeners),
    _locales.number(usage.averageListeners, decimals: 1),
    _locales.number(usage.averageClientsPerDay, decimals: 1),
    _locales.duration(usage.averageMinutesPerClient * 60),
    _locales.percent(usage.fallbackShare),
    _locales.percent(usage.availability),
  ];

  String _name(StatisticsTopItem item) => [
    _locales.itemName(item),
    if (item.detail != null) item.detail!,
  ].join(' · ');

  List<(String, String, String)> _kpis(
    StatisticsKpis current,
    StatisticsKpis previous,
  ) {
    var l = _locales;
    String change(num now, num before) => l.change(now, before) ?? '–';
    return [
      (l.kpiPlays, '–', change(current.plays, previous.plays)),
      (
        l.kpiListeningTime,
        '–',
        change(current.listenedSeconds, previous.listenedSeconds),
      ),
      (
        l.kpiAveragePlay,
        l.duration(current.averageSeconds),
        change(current.averageSeconds, previous.averageSeconds),
      ),
      (
        l.kpiCompleted,
        l.percent(current.completionRate),
        change(current.completionRate, previous.completionRate),
      ),
      (
        l.kpiSkipped,
        l.percent(current.skipRate),
        change(current.skipRate, previous.skipRate),
      ),
      (
        l.kpiListeners,
        l.listeners(current.averageActiveListeners),
        change(current.averageActiveListeners, previous.averageActiveListeners),
      ),
      (
        l.kpiTopTenShare,
        l.percent(current.topTenShare),
        change(current.topTenShare, previous.topTenShare),
      ),
      (
        l.discoveredTitle,
        current.discoveredShare == null
            ? '–'
            : l.percent(current.discoveredShare!),
        current.discoveredShare == null || previous.discoveredShare == null
            ? '–'
            : change(current.discoveredShare!, previous.discoveredShare!),
      ),
      (
        l.kpiCoverage,
        l.percent(current.coverage),
        change(current.coverage, previous.coverage),
      ),
      (
        l.kpiLivestreamTime,
        l.duration(current.livestreamSeconds),
        change(current.livestreamSeconds, previous.livestreamSeconds),
      ),
    ];
  }

  /// Loads the first available font of the [fontCandidates] or returns null.
  static Future<pw.Font?> loadFont() async {
    for (var path in fontCandidates) {
      var file = File(path);
      if (await file.exists()) {
        return pw.Font.ttf((await file.readAsBytes()).buffer.asByteData());
      }
    }

    return null;
  }
}
