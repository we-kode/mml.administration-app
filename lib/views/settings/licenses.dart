import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Lists all packages registered in the [LicenseRegistry], each unfolding
/// its license texts.
class LicensesScreen extends StatefulWidget {
  /// Initializes the screen.
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final Future<Map<String, List<LicenseEntry>>> _licenses = _load();

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final licenses = SplayTreeMap<String, List<LicenseEntry>>();
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        (licenses[package] ??= []).add(entry);
      }
    }
    return licenses;
  }

  static String _text(LicenseEntry entry) =>
      entry.paragraphs.map((p) => '${'  ' * p.indent}${p.text}').join('\n\n');

  @override
  Widget build(BuildContext context) {
    return FormPane(
      title: AppLocalizations.of(context)!.licenses,
      readOnly: true,
      onClose: () => Navigator.pop(context),
      child: FutureBuilder(
        future: _licenses,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var MapEntry(key: package, value: entries)
                  in snapshot.data!.entries)
                ExpansionTile(
                  title: Text(package),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: WkdSpace.s4),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0) const Divider(height: WkdSpace.s8),
                      SelectableText(_text(entries[i])),
                    ],
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
