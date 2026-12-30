import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/settings/settings_forms.dart';
import 'package:provider/provider.dart';

/// Entry of the settings, which opens a [form], with its [title] and a one-line
/// [info]. It is marked, while its form is shown.
class SettingsEntry extends StatelessWidget {
  /// Icon of the entry.
  final IconData icon;

  /// Name of the entry.
  final String title;

  /// Description of the entry.
  final String info;

  /// The opened form.
  final Widget form;

  /// Whether the icon is filled.
  final bool filledIcon;

  /// Whether the form can be opened.
  final bool enabled;

  /// Initializes the entry.
  const SettingsEntry({
    super.key,
    required this.icon,
    required this.title,
    required this.info,
    required this.form,
    this.filledIcon = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    var forms = Provider.of<SettingsForms>(context);
    return ListTile(
      enabled: enabled,
      selected: forms.opened == title,
      leading: Icon(icon, fill: filledIcon ? 1 : 0),
      title: Text(title),
      subtitle: Text(info, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Symbols.chevron_right),
      onTap: () => forms.open(context, title, form),
    );
  }
}
