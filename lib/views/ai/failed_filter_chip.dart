import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/select_chip.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_job_filter.dart';

/// Filter tag, which shows only the failed jobs.
class AiFailedFilterChip extends StatelessWidget {
  /// The changed filter.
  final AiJobFilter filter;

  /// Initializes the chip.
  const AiFailedFilterChip({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: filter,
      builder: (context, _) => SelectChip(
        label: AppLocalizations.of(context)!.aiFailedOnly,
        icon: Symbols.error,
        selected: filter.failedOnly,
        onPressed: () => filter.failedOnly = !filter.failedOnly,
      ),
    );
  }
}
