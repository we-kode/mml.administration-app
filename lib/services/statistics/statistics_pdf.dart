import 'dart:typed_data';
import 'package:material_ui/material_ui.dart' show Color, ColorScheme;
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/services/common/report_font.dart';
import 'package:mml_admin/services/statistics/statistics_rows.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Creates the PDF report of the listening statistics.
class StatisticsPdf {
  final AppLocalizations _locales;
  final StatisticsRows _rows;

  /// Initializes the report with its language.
  StatisticsPdf(this._locales) : _rows = StatisticsRows(_locales);

  /// Returns the [report] as PDF with the key figures, the timeline as chart and
  /// the top lists as tables. Colors are taken from the [colors] of the light
  /// theme.
  Future<Uint8List> create(StatisticsReport report, ColorScheme colors) async {
    var l = _locales;
    var font = await ReportFont.load();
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
              for (var (label, value, before) in _rows.kpis(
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
                    _rows.topRow(item, report.summary.current),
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
                  for (var item in items) [_rows.name(item), l.trend(item)],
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
                  _rows.topRow(item, report.summary.current),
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
            table(_rows.livestreamHeader(), [
              for (var usage in report.livestreams) _rows.livestreamRow(usage),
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
}
