import 'dart:typed_data';

/// Cover of a tagging session: one of the cover library or a new image.
class TaggingCover {
  /// Id of the cover in the cover library or null for a new image.
  final String? coverId;

  /// File name of the cover in the cover library.
  final String? fileName;

  /// The new image or null.
  final Uint8List? image;

  /// Initializes a cover of the cover library.
  const TaggingCover.library(this.coverId, this.fileName) : image = null;

  /// Initializes a new [image].
  const TaggingCover.image(Uint8List this.image)
    : coverId = null,
      fileName = null;
}
