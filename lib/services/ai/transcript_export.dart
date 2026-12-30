import 'dart:isolate';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show Color, ColorScheme;
import 'package:mml_admin/services/statistics/statistics_export.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Creates a formatted PDF of a transcript. Lines in square brackets, e.g.
/// `[Chorus]`, become headings, lines starting with `>` quotes and lines
/// starting with `-` list points; empty lines separate paragraphs.
class TranscriptExport {
  /// Creates the PDF of the [text] of the record with the [title] in a
  /// background isolate. Colors are taken from the [colors].
  static Future<Uint8List> pdfInBackground(
    String title,
    String text,
    ColorScheme colors,
  ) => Isolate.run(() => pdf(title, text, colors));

  /// Creates the PDF of the [text] of the record with the [title]. Colors are
  /// taken from the [colors].
  static Future<Uint8List> pdf(
    String title,
    String text,
    ColorScheme colors,
  ) async {
    var font = await StatisticsExport.loadFont();
    PdfColor color(Color c) => PdfColor.fromInt(c.toARGB32());
    var primary = color(colors.primary);
    var muted = color(colors.onSurfaceVariant);
    var document = pw.Document(
      title: title,
      theme: font == null
          ? null
          : pw.ThemeData.withFont(base: font, bold: font, italic: font),
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (context) => [
          pw.Text(title, style: pw.TextStyle(fontSize: 20, color: primary)),
          pw.SizedBox(height: 16),
          ...blocks(text, primary, muted),
        ],
      ),
    );
    return document.save();
  }

  /// Returns the formatted blocks of the [text]: headings in [primary], quotes
  /// with a bar in [muted], list points and paragraphs. A label at the start
  /// of a line, e.g. `[Summary] Text`, becomes a heading followed by the text.
  static List<pw.Widget> blocks(String text, PdfColor primary, PdfColor muted) {
    var widgets = <pw.Widget>[];
    for (var line in text.replaceAll('\r\n', '\n').split('\n')) {
      _addLine(widgets, line.trim(), primary, muted);
    }

    return widgets;
  }

  static void _addLine(
    List<pw.Widget> widgets,
    String line,
    PdfColor primary,
    PdfColor muted,
  ) {
    const body = pw.TextStyle(fontSize: 11, lineSpacing: 3);
    if (line.isEmpty) {
      widgets.add(pw.SizedBox(height: 10));
    } else if (_label.firstMatch(line) case var match?) {
      widgets.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6, bottom: 4),
          child: pw.Text(
            match.group(1)!.trim(),
            style: pw.TextStyle(fontSize: 13, color: primary),
          ),
        ),
      );
      var rest = match.group(2)!.trim();
      if (rest.isNotEmpty) {
        _addLine(widgets, rest, primary, muted);
      }
    } else if (line.startsWith('>')) {
      widgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.symmetric(vertical: 2),
          padding: const pw.EdgeInsets.only(left: 10),
          decoration: pw.BoxDecoration(
            border: pw.Border(left: pw.BorderSide(color: muted, width: 2)),
          ),
          child: pw.Text(
            line.substring(1).trim(),
            style: body.copyWith(fontStyle: pw.FontStyle.italic),
          ),
        ),
      );
    } else if (line.startsWith('- ') || line.startsWith('• ')) {
      widgets.add(
        pw.Bullet(
          text: line.substring(2).trim(),
          style: body,
          bulletColor: primary,
        ),
      );
    } else {
      widgets.add(pw.Text(line, style: body));
    }
  }

  // a section label in square brackets at the start of a line and the text after it
  static final RegExp _label = RegExp(r'^\[([^\[\]]{1,60})\]:?(.*)$');
}
