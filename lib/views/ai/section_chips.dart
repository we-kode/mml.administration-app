import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/ai/ai.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/select_chip.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/ai_section.dart';

/// Chips to switch between the sections of the AI page. Exactly one section
/// is selected.
class AiSectionChips extends StatelessWidget {
  /// The selected section.
  final ValueNotifier<AiSection> section;

  /// Initializes the chips.
  const AiSectionChips({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var (value, label, icon) in [
          (AiSection.genres, locales.aiGenres, Symbols.genres),
          (AiSection.jobs, locales.aiJobs, Symbols.pending_actions),
          (AiSection.templates, locales.aiTemplates, Symbols.description),
        ])
          if (AiViewModel.allowedSections.contains(value)) ...[
            _chip(value, label, icon),
            horizontalSpacer,
          ],
      ],
    );
  }

  Widget _chip(AiSection value, String label, IconData icon) {
    return SelectChip(
      label: label,
      icon: icon,
      selected: section.value == value,
      onPressed: () => section.value = value,
    );
  }
}
