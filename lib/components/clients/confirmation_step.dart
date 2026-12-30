import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/clients/code_input.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';

/// Step, in which the admin confirms, that the waiting [client] is the
/// expected device: compares its code, enters it or, if its app shows no
/// code, checks the person.
class ConfirmationStep extends StatefulWidget {
  /// Number of digits of the code.
  static const int codeLength = 4;

  /// The waiting client.
  final Client client;

  /// Whether the last entered code was wrong.
  final bool isWrong;

  /// Confirms the client with the entered code, or without one.
  final Future<void> Function({String? code, bool withoutCode}) onConfirm;

  /// Rejects the client.
  final VoidCallback onReject;

  /// Initializes the step.
  const ConfirmationStep({
    super.key,
    required this.client,
    required this.isWrong,
    required this.onConfirm,
    required this.onReject,
  });

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep> {
  final TextEditingController _code = TextEditingController();

  bool _confirming = false;

  bool _edited = false;

  // The client needs no code anymore, as soon as it is confirmed.
  late final bool _enters =
      widget.client.showsCode &&
      widget.client.confirmation == ClientConfirmation.enter;

  bool get _canConfirm =>
      !_confirming &&
      (!_enters || _code.text.length == ConfirmationStep.codeLength);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (!_canConfirm) {
      return;
    }

    setState(() {
      _confirming = true;
      _edited = false;
    });
    try {
      await widget.onConfirm(
        code: _enters ? _code.text : null,
        withoutCode: !widget.client.showsCode,
      );
    } finally {
      if (mounted) {
        _code.clear();
        setState(() => _confirming = false);
      }
    }
  }

  void _onChanged(String code) {
    setState(() => _edited = true);
    if (code.length == ConfirmationStep.codeLength) {
      _confirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.client.getDisplayDescription(),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: WkdSpace.s4),
        ..._content(locales, theme),
        const SizedBox(height: WkdSpace.s6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: WkdSpace.s2,
          runSpacing: WkdSpace.s2,
          children: [
            TextButton(
              onPressed: _confirming ? null : widget.onReject,
              child: Text(
                widget.client.showsCode && !_enters
                    ? locales.codeDiffers
                    : locales.rejectClient,
              ),
            ),
            if (!_enters)
              FilledButton.tonal(
                onPressed: _canConfirm ? _confirm : null,
                child: Text(
                  widget.client.showsCode
                      ? locales.codeMatches
                      : locales.personChecked,
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _content(AppLocalizations locales, ThemeData theme) {
    if (!widget.client.showsCode) {
      return [
        Icon(Symbols.warning, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: WkdSpace.s2),
        Text(locales.codeNotSupported, textAlign: TextAlign.center),
      ];
    }

    if (_enters) {
      final hasError = widget.isWrong && !_edited;
      return [
        Text(locales.enterCodeHint, textAlign: TextAlign.center),
        const SizedBox(height: WkdSpace.s4),
        CodeInput(
          length: ConfirmationStep.codeLength,
          label: locales.confirmationCode,
          hasError: hasError,
          controller: _code,
          onChanged: _onChanged,
        ),
        if (hasError) ...[
          const SizedBox(height: WkdSpace.s2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: WkdSpace.s1,
            children: [
              Icon(
                Symbols.error,
                size: WkdSize.iconSmall,
                color: theme.colorScheme.error,
              ),
              Flexible(
                child: Text(
                  locales.wrongCode,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ];
    }

    final digits = (widget.client.confirmationCode ?? '').split('').join(' ');
    return [
      Text(locales.compareCodeHint, textAlign: TextAlign.center),
      const SizedBox(height: WkdSpace.s4),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          digits,
          style: theme.textTheme.displayMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    ];
  }
}
