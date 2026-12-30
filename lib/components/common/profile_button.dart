import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/extensions/settings/theme_mode.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';

/// Avatar of the signed in admin, which opens the profile menu with the
/// settings, the password, the sessions, the appearance, an available update
/// and the logout.
class ProfileButton extends StatelessWidget {
  /// Name of the signed in admin, if known.
  final String? name;

  /// Name of the server the admin is signed in to, if known.
  final String? server;

  /// Called when the admin chooses the settings.
  final VoidCallback onSettings;

  /// Called when the admin chooses to change the password, null hides the
  /// entry.
  final VoidCallback? onChangePassword;

  /// Called when the admin chooses the sessions, null hides the entry.
  final VoidCallback? onSessions;

  /// The chosen theme mode.
  final ThemeMode themeMode;

  /// Called when the admin chooses another theme mode.
  final ValueChanged<ThemeMode>? onThemeMode;

  /// Version of an available update, which marks the avatar, or null.
  final String? update;

  /// Called when the admin chooses the available update.
  final VoidCallback? onUpdate;

  /// Called when the admin chooses to log out.
  final VoidCallback onLogout;

  /// Initializes the button.
  const ProfileButton({
    super.key,
    this.name,
    this.server,
    required this.onSettings,
    this.onChangePassword,
    this.onSessions,
    this.themeMode = ThemeMode.system,
    this.onThemeMode,
    this.update,
    this.onUpdate,
    required this.onLogout,
  });

  /// Returns up to two initials of the [name] or null, if it has none.
  static String? initials(String? name) {
    var parts = (name ?? '')
        .split(RegExp(r'[\s._@-]+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    if (parts.isEmpty) {
      return null;
    }

    return parts.map((part) => part.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);

    return MenuAnchor(
      alignmentOffset: const Offset(0, WkdSpace.s1),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WkdSpace.s4,
            WkdSpace.s2,
            WkdSpace.s4,
            WkdSpace.s3,
          ),
          child: Row(
            children: [
              _avatar(theme),
              const SizedBox(width: WkdSpace.s3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name != null)
                    Text(name!, style: theme.textTheme.titleSmall),
                  if (server != null)
                    Text(
                      server!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Symbols.settings),
          trailingIcon: KeyHint(
            '${ShortcutKeys.primary(locales)} ${ShortcutKeys.alt} S',
          ),
          onPressed: onSettings,
          child: Text(locales.settings),
        ),
        if (onChangePassword != null)
          MenuItemButton(
            leadingIcon: const Icon(Symbols.key),
            onPressed: onChangePassword,
            child: Text(locales.changePassword),
          ),
        if (onSessions != null)
          MenuItemButton(
            leadingIcon: const Icon(Symbols.devices),
            onPressed: onSessions,
            child: Text(locales.sessions),
          ),
        if (onThemeMode != null)
          // A menu item keeps the row aligned with the other entries; the
          // row itself does nothing, only its segments choose the mode.
          MenuItemButton(
            leadingIcon: const Icon(Symbols.contrast),
            style: MenuItemButton.styleFrom(
              disabledForegroundColor: theme.colorScheme.onSurface,
              disabledIconColor: theme.colorScheme.onSurfaceVariant,
            ),
            trailingIcon: Padding(
              padding: const EdgeInsets.only(left: WkdSpace.s6),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  for (var mode in ThemeMode.values)
                    ButtonSegment(
                      value: mode,
                      label: Text(mode.label(locales)),
                    ),
                ],
                selected: {themeMode},
                onSelectionChanged: (modes) => onThemeMode!(modes.single),
              ),
            ),
            child: Text(locales.display),
          ),
        if (update != null)
          MenuItemButton(
            leadingIcon: Icon(
              Symbols.upgrade,
              color: theme.colorScheme.onTertiaryContainer,
            ),
            style: MenuItemButton.styleFrom(
              backgroundColor: theme.colorScheme.tertiaryContainer,
              foregroundColor: theme.colorScheme.onTertiaryContainer,
            ),
            onPressed: onUpdate,
            child: Text(locales.updateAvailable(update!)),
          ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Symbols.logout),
          onPressed: onLogout,
          child: Text(locales.logout),
        ),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: locales.profile,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        icon: Badge(
          isLabelVisible: update != null,
          smallSize: WkdSpace.s2,
          child: _avatar(theme),
        ),
      ),
    );
  }

  Widget _avatar(ThemeData theme) {
    var text = initials(name);
    return CircleAvatar(
      radius: WkdSpace.s4,
      backgroundColor: theme.colorScheme.primaryContainer,
      foregroundColor: theme.colorScheme.onPrimaryContainer,
      child: text == null
          ? const Icon(Symbols.person)
          : Text(text, style: theme.textTheme.labelLarge),
    );
  }
}
