import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/backup/backup_part_dialog.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';

/// Field of a folder or file name of the backup, which is composed of parts
/// shown as chips. A chip opens its options, dragging or the control key with
/// an arrow key moves it.
class BackupPartsField extends FormField<List<BackupPart>> {
  /// Initializes the field with the [label] and the first [parts]. The
  /// [suffix] is shown behind the field.
  BackupPartsField({
    super.key,
    required String label,
    required List<BackupPart> parts,
    required ValueChanged<List<BackupPart>> onChanged,
    super.validator,
    Widget? suffix,
  }) : super(
         initialValue: parts,
         autovalidateMode: AutovalidateMode.always,
         builder: (field) => _BackupParts(
           label: label,
           parts: field.value!,
           error: field.errorText,
           suffix: suffix,
           onChanged: (parts) {
             field.didChange(parts);
             onChanged(parts);
           },
         ),
       );
}

class _BackupParts extends StatelessWidget {
  final String label;
  final List<BackupPart> parts;
  final String? error;
  final Widget? suffix;
  final ValueChanged<List<BackupPart>> onChanged;

  const _BackupParts({
    required this.label,
    required this.parts,
    required this.error,
    required this.suffix,
    required this.onChanged,
  });

  Future<void> _add(BuildContext context, BackupPartType type) async {
    BackupPart? part = switch (type) {
      BackupPartType.text => await showBackupPartDialog(
        context,
        const BackupPart.text(''),
      ),
      BackupPartType.year => BackupPart(type, digits: 4),
      BackupPartType.month || BackupPartType.day => BackupPart(type, digits: 2),
      BackupPartType.trackNumber => BackupPart(type, digits: 3),
      _ => BackupPart(type),
    };
    if (part != null) {
      onChanged([...parts, part]);
    }
  }

  Future<void> _edit(BuildContext context, int index) async {
    var part = await showBackupPartDialog(context, parts[index]);
    if (part != null) {
      onChanged([...parts]..[index] = part);
    }
  }

  void _move(int from, int to) {
    var changed = [...parts];
    changed.insert(to, changed.removeAt(from));
    onChanged(changed);
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        suffixIcon: suffix,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      child: Wrap(
        spacing: WkdSpace.s1,
        runSpacing: WkdSpace.s2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < parts.length; i++) _chip(context, locales, i),
          _addButton(context, locales),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, AppLocalizations locales, int index) {
    var text = parts[index].label(locales);
    var chip = InputChip(
      label: Text(text),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onPressed: () => _edit(context, index),
      onDeleted: () => onChanged([...parts]..removeAt(index)),
      deleteButtonTooltipMessage: locales.remove,
    );
    return DragTarget<(Object, int)>(
      // Parts are only moved within their name.
      onWillAcceptWithDetails: (details) =>
          identical(details.data.$1, parts) && details.data.$2 != index,
      onAcceptWithDetails: (details) => _move(details.data.$2, index),
      builder: (context, candidates, _) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: candidates.isEmpty
              ? null
              : Border(
                  left: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: WkdSpace.s1 / 2,
                  ),
                ),
        ),
        child: Semantics(
          customSemanticsActions: {
            if (index > 0)
              CustomSemanticsAction(label: locales.backupMovePartBack): () =>
                  _move(index, index - 1),
            if (index < parts.length - 1)
              CustomSemanticsAction(label: locales.backupMovePartForward): () =>
                  _move(index, index + 1),
          },
          child: CallbackShortcuts(
            bindings: {
              if (index > 0)
                const SingleActivator(
                  LogicalKeyboardKey.arrowLeft,
                  control: true,
                ): () =>
                    _move(index, index - 1),
              if (index < parts.length - 1)
                const SingleActivator(
                  LogicalKeyboardKey.arrowRight,
                  control: true,
                ): () =>
                    _move(index, index + 1),
            },
            child: Draggable<(Object, int)>(
              data: (parts, index),
              feedback: Material(
                type: MaterialType.transparency,
                child: Chip(label: Text(text)),
              ),
              childWhenDragging: Opacity(opacity: _draggedOpacity, child: chip),
              child: chip,
            ),
          ),
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context, AppLocalizations locales) =>
      MenuAnchor(
        menuChildren: [
          for (var (text, name) in [
            ('-', locales.backupAddHyphen),
            ('_', locales.backupAddUnderscore),
            (' ', locales.backupAddSpace),
          ])
            MenuItemButton(
              onPressed: () => onChanged([...parts, BackupPart.text(text)]),
              child: Text(name),
            ),
          MenuItemButton(
            onPressed: () => _add(context, BackupPartType.text),
            child: Text(locales.backupAddText),
          ),
          const Divider(),
          for (var type in BackupPartType.values)
            if (type != BackupPartType.text)
              MenuItemButton(
                onPressed: () => _add(context, type),
                child: Text(type.label(locales)),
              ),
        ],
        builder: (context, menu, _) => IconButton(
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Symbols.add, size: WkdSize.iconSmall),
          tooltip: locales.backupAddPart,
          visualDensity: VisualDensity.compact,
        ),
      );
}

/// Opacity of a chip, while it is dragged.
const double _draggedOpacity = 0.38;
