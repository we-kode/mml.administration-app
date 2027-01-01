import 'package:flutter/foundation.dart';

/// View model of the upload page.
abstract final class UploadViewModel {
  /// Route of the upload page.
  static const String route = '/upload';

  /// Whether the upload page shows the tagging session instead of the ways to
  /// upload.
  static final ValueNotifier<bool> showsTagging = ValueNotifier(false);
}
