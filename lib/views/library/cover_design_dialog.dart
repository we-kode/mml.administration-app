import 'dart:typed_data';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/common/sparkles_animation.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/view_models/library/cover_design.dart';

/// Dialog, in which the AI creates a cover from a description. It is closed
/// with the image.
class CoverDesignDialog extends StatefulWidget {
  /// Creates the cover; tests pass their own.
  final Future<Uint8List> Function(String description)? design;

  /// Initializes the dialog.
  const CoverDesignDialog({super.key, this.design});

  @override
  State<CoverDesignDialog> createState() => _CoverDesignDialogState();
}

class _CoverDesignDialogState extends State<CoverDesignDialog> {
  final TextEditingController _description = TextEditingController();
  late final CoverDesignViewModel _vm = CoverDesignViewModel(
    design: widget.design,
  );

  @override
  void dispose() {
    _vm.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => _dialog(context),
  );

  Widget _dialog(BuildContext context) {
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
                onPressed: _vm.busy || _description.text.trim().isEmpty
                    ? null
                    : () => _vm.create(locales, _description.text.trim()),
                icon: _vm.busy
                    ? const SparklesAnimation(size: WkdSize.iconSmall)
                    : const Icon(Symbols.auto_awesome),
                label: Text(
                  _vm.busy ? locales.coverAiBusy : locales.coverAiCreate,
                ),
              ),
              if (_vm.error != null)
                InlineStatus(text: _vm.error!, kind: InlineStatusKind.error),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(WkdShape.medium),
                  child: SizedBox.square(
                    dimension: WkdSize.dropdown,
                    child: _vm.cover == null
                        ? ColoredBox(
                            color: colors.surfaceContainerHighest,
                            child: Icon(
                              Symbols.imagesmode,
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        : Image.memory(_vm.cover!, fit: BoxFit.cover),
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
          onPressed: _vm.cover == null || _vm.busy
              ? null
              : () => Navigator.pop(context, _vm.cover),
          autofocus: false,
        ),
      ],
    );
  }
}
