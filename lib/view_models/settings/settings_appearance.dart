import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/types/settings/color_palette.dart';

/// View model of the theme mode, color palette and language of the app.
class SettingsAppearanceViewModel {
  /// Service, which stores the appearance and notifies about changes.
  final AppearanceService appearance = AppearanceService.getInstance();

  /// Color palettes the user can choose on this device.
  List<ColorPalette> get palettes => ColorPalette.values
      .where(
        (palette) =>
            palette != ColorPalette.system || appearance.systemColorsAvailable,
      )
      .toList();

  /// Chosen color palette or WeKoDe, if the chosen one is not available on
  /// this device.
  ColorPalette get palette => palettes.contains(appearance.palette)
      ? appearance.palette
      : ColorPalette.wekode;
}
