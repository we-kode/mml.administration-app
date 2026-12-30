import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/share_options_fields.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/models/share/share_response.dart';

/// Creates the share link with the [ShareOptions] and whether they are used as
/// defaults from now on. Returns the link or null, if it was not created.
typedef CreateShareLink =
    Future<ShareResponse?> Function(ShareOptions options, bool useAsDefault);

/// Form, shown in a side sheet, which creates a share link in two steps: the
/// options of the link and the created link to copy.
class ShareDialog extends StatefulWidget {
  /// The options the form starts with.
  final ShareOptions options;

  /// Whether the options are asked for. Otherwise the link is created with
  /// the [options] right away.
  final bool ask;

  /// Creates the link.
  final CreateShareLink create;

  /// Initializes the form.
  const ShareDialog({
    super.key,
    required this.options,
    required this.create,
    this.ask = true,
  });

  @override
  State<ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<ShareDialog> {
  bool _useAsDefault = false;
  bool _creating = false;
  ShareResponse? _response;

  @override
  void initState() {
    super.initState();
    if (!widget.ask) {
      _create();
    }
  }

  Future<void> _create() async {
    setState(() => _creating = true);
    var response = await widget.create(widget.options, _useAsDefault);
    if (!mounted) {
      return;
    }
    if (response == null && !widget.ask) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _creating = false;
      _response = response;
    });
  }

  bool get _created => _response != null || !widget.ask;

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;

    return FormPane(
      title: locales.share,
      saveLabel: _created ? locales.close : locales.share,
      requireChange: false,
      readOnly: _created && _response == null,
      steps: widget.ask
          ? [locales.shareStepOptions, locales.shareStepLink]
          : [],
      currentStep: _created ? 1 : 0,
      onClose: _creating ? null : () => Navigator.pop(context),
      onSave: _created ? () => Navigator.pop(context) : _create,
      child: _created ? _result(locales) : _options(locales),
    );
  }

  Widget _options(AppLocalizations locales) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ShareOptionsFields(options: widget.options),
      verticalSpacer,
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(locales.shareUseAsDefault),
        value: _useAsDefault,
        onChanged: (value) => setState(() => _useAsDefault = value!),
      ),
    ],
  );

  Widget _result(AppLocalizations locales) {
    var response = _response;
    if (response == null) {
      return const Center(child: CircularProgressIndicator());
    }

    var theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CopyField(label: locales.shareLinkCreated, value: response.url),
        verticalSpacer,
        Text(
          locales.shareLinkHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
