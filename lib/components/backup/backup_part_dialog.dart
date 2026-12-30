import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_date_name.dart';
import 'package:mml_admin/types/backup/backup_letter_case.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';

/// Shows the options of the [part] in a dialog. Returns the changed part or
/// null, if the dialog was cancelled.
Future<BackupPart?> showBackupPartDialog(
  BuildContext context,
  BackupPart part,
) => showDialog<BackupPart>(
  context: context,
  barrierDismissible: false,
  builder: (_) => BackupPartDialog(part: part),
);

/// Dialog with the options of a part of a folder or file name.
class BackupPartDialog extends StatefulWidget {
  /// The part.
  final BackupPart part;

  /// Initializes the dialog.
  const BackupPartDialog({super.key, required this.part});

  @override
  State<BackupPartDialog> createState() => _BackupPartDialogState();
}

class _BackupPartDialogState extends State<BackupPartDialog> {
  static final RegExp _invalid = RegExp(r'[\\/:*?"<>|\x00-\x1f]');

  late final TextEditingController _text = TextEditingController(
    text: widget.part.text,
  );
  late final TextEditingController _fallback = TextEditingController(
    text: widget.part.fallback,
  );
  late BackupPart _format = widget.part;
  late BackupLetterCase _letterCase = widget.part.letterCase;
  late String? _space = widget.part.space;

  BackupPartType get _type => widget.part.type;

  @override
  void dispose() {
    _text.dispose();
    _fallback.dispose();
    super.dispose();
  }

  /// The formats of the type or none, if it has only one.
  List<BackupPart> get _formats => switch (_type) {
    BackupPartType.year => _digits([4, 2]),
    BackupPartType.month => [
      ..._digits([2, 1]),
      for (var name in BackupDateName.values) BackupPart(_type, name: name),
    ],
    BackupPartType.day => _digits([2, 1]),
    BackupPartType.weekday => [
      for (var name in BackupDateName.values.reversed)
        BackupPart(_type, name: name),
    ],
    BackupPartType.session => _digits([1, 2, 3]),
    BackupPartType.trackNumber => _digits([1, 2, 3, 4, 5]),
    _ => const [],
  };

  List<BackupPart> _digits(List<int> digits) => [
    for (var count in digits) BackupPart(_type, digits: count),
  ];

  /// Whether both have the same format. Parts without digits show the
  /// smallest number, years all digits.
  static bool _sameFormat(BackupPart a, BackupPart b) {
    int digits(BackupPart part) =>
        part.digits ?? (part.type == BackupPartType.year ? 4 : 1);
    if (a.type == BackupPartType.weekday) {
      return (a.name ?? BackupDateName.long) == (b.name ?? BackupDateName.long);
    }
    return a.name == b.name && (a.name != null || digits(a) == digits(b));
  }

  String? _error(AppLocalizations locales) {
    if (_type == BackupPartType.text && _text.text.isEmpty) {
      return locales.backupTextMissing;
    }
    return _text.text.contains(_invalid) || _fallback.text.contains(_invalid)
        ? locales.backupInvalidChars
        : null;
  }

  void _submit() {
    if (_error(AppLocalizations.of(context)!) != null) {
      return;
    }

    Navigator.pop(
      context,
      BackupPart(
        _type,
        text: _type == BackupPartType.text ? _text.text : null,
        digits: _format.digits,
        name: _format.name,
        letterCase: _letterCase,
        space: _space,
        fallback: _type.isOptional && _fallback.text.isNotEmpty
            ? _fallback.text
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var error = _error(locales);
    var hasText = _type == BackupPartType.text;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.pop(context),
      },
      child: AlertDialog(
        title: Text(_type.label(locales)),
        scrollable: true,
        content: SizedBox(
          width: _width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: WkdSpace.s4,
            children: [
              if (hasText)
                _textField(_text, locales.backupPartText, error: error),
              if (_formats case var formats when formats.isNotEmpty)
                _dropdown<BackupPart>(
                  label: locales.backupFormat,
                  values: formats,
                  selected:
                      formats
                          .where((format) => _sameFormat(format, _format))
                          .firstOrNull ??
                      formats.first,
                  labelOf: (format) => format.example(locales)!,
                  onChanged: (format) => _format = format,
                ),
              if (_type.isText) ...[
                _dropdown<BackupLetterCase>(
                  label: locales.backupLetterCase,
                  values: BackupLetterCase.values,
                  selected: _letterCase,
                  labelOf: (letterCase) => letterCase.label(locales),
                  onChanged: (letterCase) => _letterCase = letterCase,
                ),
                _dropdown<String?>(
                  label: locales.backupSpaces,
                  values: {null, '_', '-', '', _space}.toList(),
                  selected: _space,
                  labelOf: (space) => switch (space) {
                    null => locales.backupSpacesKeep,
                    '' => locales.backupSpacesRemove,
                    _ => locales.backupSpacesReplace('„$space“'),
                  },
                  onChanged: (space) => _space = space,
                ),
              ],
              if (_type.isOptional)
                _textField(
                  _fallback,
                  locales.backupFallback,
                  helper: locales.backupFallbackInfo,
                  error: error,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(locales.cancel),
          ),
          DialogPrimaryButton(
            onPressed: error == null ? _submit : null,
            label: locales.apply,
            autofocus: !hasText,
          ),
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? helper,
    String? error,
  }) => TextField(
    controller: controller,
    autofocus: _type == BackupPartType.text,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      errorText: error,
    ),
    onChanged: (_) => setState(() {}),
    onSubmitted: (_) => _submit(),
  );

  Widget _dropdown<T>({
    required String label,
    required List<T> values,
    required T selected,
    required String Function(T value) labelOf,
    required ValueChanged<T> onChanged,
  }) => DropdownButtonFormField<T>(
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (var value in values)
        DropdownMenuItem(value: value, child: Text(labelOf(value))),
    ],
    onChanged: (value) => onChanged(value as T),
  );
}

/// Width of the content of the dialog (20rem).
const double _width = WkdSpace.s4 * 20;
