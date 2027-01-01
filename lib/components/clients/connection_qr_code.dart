import 'package:barcode_widget/barcode_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/settings/appearance.dart';

/// QR code of the [data], which devices scan to connect, with the logo in
/// its middle. It fills the square, which its parent gives it, and keeps the
/// light colors in both themes, so every camera reads it.
class ConnectionQrCode extends StatelessWidget {
  /// The encoded data.
  final String data;

  /// Initializes the QR code.
  const ConnectionQrCode({super.key, required this.data});

  /// Share of the side of the code, which the logo takes.
  static const double _logoShare = 0.18;

  /// Share of the white circle, which the logo fills.
  static const double _logoFill = 0.53;

  @override
  Widget build(BuildContext context) {
    final colors = AppearanceService.getInstance()
        .theme(Brightness.light)
        .colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Stack(
          alignment: Alignment.center,
          children: [
            BarcodeWidget(
              padding: const EdgeInsets.all(WkdSpace.s4),
              barcode: Barcode.qrCode(),
              color: colors.primary,
              backgroundColor: colors.surfaceContainerLowest,
              width: side,
              height: side,
              data: data,
              errorBuilder: (context, error) => Center(child: Text(error)),
            ),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                shape: BoxShape.circle,
              ),
              width: side * _logoShare,
              height: side * _logoShare,
              child: FractionallySizedBox(
                widthFactor: _logoFill,
                heightFactor: _logoFill,
                child: Assets.images.logo.image(),
              ),
            ),
          ],
        );
      },
    );
  }
}
