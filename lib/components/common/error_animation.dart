import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/status_animation.dart';
import 'package:mml_admin/gen/assets.gen.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/util/lottie_colors.dart';

/// Animation for a error symbol.
class ErrorAnimation extends StatelessWidget {
  /// [StopFunction] called, when animation ends.
  final StopFunction? onStop;

  /// Initializes the animation.
  const ErrorAnimation({super.key, this.onStop});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return StatusAnimation(
      asset: Assets.animations.error,
      delegates: lottieColors({
        lottieRed: colors.error,
        lottieWhite: colors.onError,
        lottieLightGrey: colors.outlineVariant,
      }),
      onStop: onStop,
    );
  }
}
