import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/services/ai/transcript_export.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  test('formats labels, quotes, points and paragraphs', () {
    var blocks = TranscriptExport.blocks(
      '[Chorus]\nAmazing grace\n\n> A quote\n- A point',
      PdfColors.blue,
      PdfColors.grey,
    );

    expect(blocks.map((b) => b.runtimeType), [
      pw.Padding,
      pw.Text,
      pw.SizedBox,
      pw.Container,
      pw.Bullet,
    ]);
  });

  test('a label at the start of a line becomes a heading', () {
    var blocks = TranscriptExport.blocks(
      '[Zitate] > Ein Zitat\n[Zusammenfassung]: Ein Text',
      PdfColors.blue,
      PdfColors.grey,
    );

    expect(blocks.map((b) => b.runtimeType), [
      pw.Padding,
      pw.Container,
      pw.Padding,
      pw.Text,
    ]);
  });

  test('creates a pdf', () async {
    var bytes = await TranscriptExport.pdf(
      'Amazing Grace',
      '[Verse 1]\nAmazing grace, how sweet the sound',
      lightColorScheme,
    );

    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
  });
}
