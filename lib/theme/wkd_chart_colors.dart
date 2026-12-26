import 'package:material_ui/material_ui.dart';

/// Colors of the series of charts and graphics of the WeKoDe design system,
/// to be used in this order. They have no status meaning and are never used
/// for text or controls.
abstract final class WkdChartColors {
  /// Colors of the light theme.
  static const light = [
    Color(0xFF0E42A0),
    Color(0xFF8A5A00),
    Color(0xFF2E6B4F),
    Color(0xFF9A4A2A),
    Color(0xFF335B66),
    Color(0xFF6E4B9E),
  ];

  /// Colors of the dark theme.
  static const dark = [
    Color(0xFFB3C6E8),
    Color(0xFFE5B45A),
    Color(0xFF8FCFA8),
    Color(0xFFF0A585),
    Color(0xFFA3CDDB),
    Color(0xFFCBB4F0),
  ];

  /// Returns the colors of the theme of the [context].
  static List<Color> of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? light : dark;
}
