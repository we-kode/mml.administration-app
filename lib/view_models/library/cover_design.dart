import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/ai/ai_suggestion_exception.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the dialog, in which the AI creates a cover.
class CoverDesignViewModel extends ChangeNotifier with DisposableNotifier {
  final CancelToken _token = CancelToken();
  late final Future<Uint8List> Function(String description) _design;

  /// The created cover or null.
  Uint8List? cover;

  /// Error of the last attempt or null.
  String? error;

  /// Whether the AI creates a cover at the moment.
  bool busy = false;

  /// Initializes the view model, which creates covers with the [design]
  /// function, by default with the [AiService].
  CoverDesignViewModel({
    Future<Uint8List> Function(String description)? design,
  }) {
    _design =
        design ??
        (description) => AiService.getInstance().designCover(
          description,
          cancelToken: _token,
        );
  }

  /// Creates a cover from the [description]. The previous one is kept, if it
  /// fails.
  Future<void> create(AppLocalizations locales, String description) async {
    if (busy || description.isEmpty) {
      return;
    }

    busy = true;
    error = null;
    notifyListeners();
    try {
      cover = await _design(description);
    } on AiSuggestionException catch (e) {
      error = locales.aiSuggestionFailed(e.message);
    } on DioException catch (e) {
      error = locales.aiSuggestionFailed(
        '${e.response?.statusCode ?? e.message ?? ''}',
      );
    }

    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _token.cancel();
    super.dispose();
  }
}
