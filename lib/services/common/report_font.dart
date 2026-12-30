import 'dart:io';
import 'package:pdf/widgets.dart';

/// System font, which is embedded into the PDF files of the app.
abstract class ReportFont {
  /// System fonts with latin and cyrillic letters, which are embedded into the
  /// PDF if available. Otherwise the standard font without cyrillic letters is
  /// used.
  static const List<String> candidates = [
    'C:/Windows/Fonts/arial.ttf',
    '/System/Library/Fonts/Supplemental/Arial.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/TTF/DejaVuSans.ttf',
  ];

  /// Loads the first available font of the [candidates] or returns null.
  static Future<Font?> load() async {
    for (var path in candidates) {
      var file = File(path);
      if (await file.exists()) {
        return Font.ttf((await file.readAsBytes()).buffer.asByteData());
      }
    }

    return null;
  }
}
