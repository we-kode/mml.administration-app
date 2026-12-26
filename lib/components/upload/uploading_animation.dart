import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/util/lottie_colors.dart';

/// Animation for the file uploading.
class UploadAnimation extends StatelessWidget {
  /// Initializes the animation.
  const UploadAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.loading,
      delegates: lottieColors({
        lottieBlue: colors.primary,
        lottieOutline: colors.outline,
      }),
      repeat: true,
      animate: true,
      fit: BoxFit.contain,
    );
  }
}
