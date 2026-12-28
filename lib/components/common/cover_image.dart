import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/shimmer_cover.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';

/// Image of the cover stored in the file with the [fileName] on the server.
class CoverImage extends StatelessWidget {
  /// Name of the file.
  final String fileName;

  /// How the image fills its space.
  final BoxFit? fit;

  /// Width of the shown image in logical pixels, by which large images are
  /// decoded smaller, or null to decode the whole image.
  final double? width;

  /// Initializes the image.
  const CoverImage(this.fileName, {super.key, this.fit, this.width});

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    cacheKey: fileName,
    imageUrl: fileName,
    fit: fit,
    memCacheWidth: width == null
        ? null
        : (width! * MediaQuery.devicePixelRatioOf(context)).ceil(),
    placeholder: (context, url) => const ShimmerCover(),
    errorWidget: (context, url, error) => const Icon(Symbols.music_note_2),
    cacheManager: ImageCacheManager(),
  );
}
