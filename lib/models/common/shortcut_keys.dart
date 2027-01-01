import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Keys and labels of the keyboard shortcuts on the current platform: the
/// command, option and delete keys of a Mac keyboard on macOS, the control,
/// alt and delete keys elsewhere.
abstract final class ShortcutKeys {
  static bool get _mac => defaultTargetPlatform == TargetPlatform.macOS;

  /// Label of the modifier of the shortcuts, like "Strg" or "⌘".
  static String primary(AppLocalizations locales) =>
      _mac ? '⌘' : locales.keyControl;

  /// Label of the alternate modifier, like "Alt" or "⌥".
  static String get alt => _mac ? '⌥' : 'Alt';

  /// Label of the key, which deletes, like "Entf" or "⌫".
  static String delete(AppLocalizations locales) =>
      _mac ? '⌫' : locales.keyDelete;

  /// Label of the key, which opens, like "Enter" or "↩".
  static String get enter => _mac ? '↩' : 'Enter';

  /// Label of the key, which closes, like "Esc" or "esc".
  static String get escape => _mac ? 'esc' : 'Esc';

  /// Keys, which delete: the delete key and, on macOS, the backspace key,
  /// which is labeled delete there.
  static List<LogicalKeyboardKey> get deleteKeys => [
    LogicalKeyboardKey.delete,
    if (_mac) LogicalKeyboardKey.backspace,
  ];

  /// Creates the shortcut of the [key] with the modifier of the shortcuts
  /// and, with [alt], the alternate modifier.
  static SingleActivator activator(
    LogicalKeyboardKey key, {
    bool alt = false,
  }) => SingleActivator(key, control: !_mac, meta: _mac, alt: alt);
}
