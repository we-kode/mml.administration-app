import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';

/// Image, which is enlarged by a click until the next click.
class ZoomableImage extends StatelessWidget {
  /// Builds the image; the enlarged image closes, when it returns null.
  final Widget? Function(BuildContext context) builder;

  /// Rebuilds the image, also the enlarged one, when it notifies.
  final Listenable? listenable;

  /// Label of the action enlarging the image; the cover by default.
  final String? label;

  /// Initializes the zoomable [image].
  ZoomableImage({super.key, required Widget image, this.label})
    : builder = ((_) => image),
      listenable = null;

  /// Initializes the image of the [builder], which changes with the
  /// [listenable] and is also updated while it is enlarged.
  const ZoomableImage.live({
    super.key,
    required this.builder,
    required Listenable this.listenable,
    this.label,
  });

  /// Share of the window the enlarged image takes.
  static const double _enlargedShare = 0.8;

  // Windows has no magnifier cursors and shows the arrow instead.
  static bool get _hasZoomCursors =>
      defaultTargetPlatform != TargetPlatform.windows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label ?? AppLocalizations.of(context)!.enlargeCover,
      child: MouseRegion(
        cursor: _hasZoomCursors
            ? SystemMouseCursors.zoomIn
            : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _enlarge(context),
          child: _image(context),
        ),
      ),
    );
  }

  Widget _image(BuildContext context) => listenable == null
      ? builder(context) ?? const SizedBox.shrink()
      : ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => builder(context) ?? const SizedBox.shrink(),
        );

  Widget _enlarged(BuildContext context) {
    var image = builder(context);
    if (image == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop();
        }
      });
    }
    return image ?? const SizedBox.shrink();
  }

  void _enlarge(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => MouseRegion(
        cursor: _hasZoomCursors
            ? SystemMouseCursors.zoomOut
            : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(WkdShape.medium),
                child: SizedBox.square(
                  dimension: constraints.biggest.shortestSide * _enlargedShare,
                  child: listenable == null
                      ? _enlarged(context)
                      : ListenableBuilder(
                          listenable: listenable!,
                          builder: (context, _) => _enlarged(context),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
