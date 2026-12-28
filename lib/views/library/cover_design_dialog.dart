import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/common/sparkles_animation.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/ai_suggestion_exception.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/inline_status_kind.dart';

/// Dialog, in which the AI creates a cover from a description. It is closed
/// with the image.
class CoverDesignDialog extends StatefulWidget {
  /// Creates the cover, the [AiService] if not set.
  final Future<Uint8List> Function(String description)? design;

  /// Initializes the dialog.
  const CoverDesignDialog({super.key, this.design});

  @override
  State<CoverDesignDialog> createState() => _CoverDesignDialogState();
}

class _CoverDesignDialogState extends State<CoverDesignDialog> {
  final TextEditingController _description = TextEditingController();
  final CancelToken _token = CancelToken();
  Uint8List? _cover;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _token.cancel();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    var locales = AppLocalizations.of(context)!;
    var description = _description.text.trim();
    if (_busy || description.isEmpty) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    Uint8List? cover;
    String? error;
    try {
      cover =
          await (widget.design?.call(description) ??
              AiService.getInstance().designCover(
                description,
                cancelToken: _token,
              ));
    } on AiSuggestionException catch (e) {
      error = locales.aiSuggestionFailed(e.message);
    } on DioException catch (e) {
      error = locales.aiSuggestionFailed(
        '${e.response?.statusCode ?? e.message ?? ''}',
      );
    }

    if (mounted) {
      setState(() {
        _busy = false;
        _cover = cover ?? _cover;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(locales.coverAi),
      content: SizedBox(
        width: WkdSize.dialog,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: WkdSpace.s3,
            children: [
              Text(locales.coverAiInfo),
              TextField(
                controller: _description,
                autofocus: true,
                maxLength: 1000,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: locales.coverAiDescription,
                ),
                onChanged: (_) => setState(() {}),
              ),
              FilledButton.tonalIcon(
                onPressed: _busy || _description.text.trim().isEmpty
                    ? null
                    : _create,
                icon: _busy
                    ? const SparklesAnimation(size: WkdSize.iconSmall)
                    : const Icon(Symbols.auto_awesome),
                label: Text(
                  _busy ? locales.coverAiBusy : locales.coverAiCreate,
                ),
              ),
              if (_error != null)
                InlineStatus(text: _error!, kind: InlineStatusKind.error),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(WkdShape.medium),
                  child: SizedBox.square(
                    dimension: WkdSize.dropdown,
                    child: _cover == null
                        ? ColoredBox(
                            color: colors.surfaceContainerHighest,
                            child: Icon(
                              Symbols.imagesmode,
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        : Image.memory(_cover!, fit: BoxFit.cover),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
        DialogPrimaryButton(
          label: locales.coverAiApply,
          onPressed: _cover == null || _busy
              ? null
              : () => Navigator.pop(context, _cover),
          autofocus: false,
        ),
      ],
    );
  }
}
