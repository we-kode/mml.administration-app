import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations_en.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';

void main() {
  final locales = AppLocalizationsEn();

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('shortcuts use the keys of a Mac keyboard on macOS', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    expect(ShortcutKeys.primary(locales), '⌘');
    expect(ShortcutKeys.alt, '⌥');
    final save = ShortcutKeys.activator(LogicalKeyboardKey.keyS);
    expect(save.meta, isTrue);
    expect(save.control, isFalse);
    expect(ShortcutKeys.deleteKeys, contains(LogicalKeyboardKey.backspace));
  });

  test('shortcuts use the control and alt keys elsewhere', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    expect(ShortcutKeys.primary(locales), locales.keyControl);
    expect(ShortcutKeys.alt, 'Alt');
    final save = ShortcutKeys.activator(LogicalKeyboardKey.keyS);
    expect(save.control, isTrue);
    expect(save.meta, isFalse);
    expect(ShortcutKeys.deleteKeys, [LogicalKeyboardKey.delete]);
  });
}
