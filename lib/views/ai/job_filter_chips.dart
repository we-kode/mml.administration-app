import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_job_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/select_option.dart';
import 'package:mml_admin/types/ai/ai_job_state.dart';
import 'package:mml_admin/types/ai/ai_job_step.dart';

/// Filter tags of the AI jobs by their states and steps, each chosen in a
/// dialog, with the button to remove all of them.
class AiJobFilterChips extends ListSubfilterView {
  /// Initializes the chips, which change the [filter].
  const AiJobFilterChips({super.key, required AiJobFilter super.filter});

  AiJobFilter get _filter => filter as AiJobFilter;

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var states = [
      SelectOption(AiJobState.waiting, locales.aiJobPending),
      SelectOption(AiJobState.running, locales.aiJobRunning),
      SelectOption(AiJobState.retrying, locales.aiJobRetrying),
      SelectOption(AiJobState.failed, locales.aiJobFailed),
    ];
    var steps = [
      SelectOption(AiJobStep.transcribe, locales.aiStepTranscribe),
      SelectOption(AiJobStep.prepare, locales.aiStepPrepare),
      SelectOption(AiJobStep.title, locales.aiStepTitle),
      SelectOption(AiJobStep.embed, locales.aiStepEmbed),
    ];
    return ListenableBuilder(
      listenable: filter,
      builder: (context, _) => FilterTagBar(
        onClear: _filter.isActive ? _filter.clear : null,
        tags: [
          _chip(
            context,
            locales.aiJobStateFilter,
            Symbols.pending_actions,
            states,
            _filter.states,
            _filter.excludeStates,
            _filter.setStates,
          ),
          _chip(
            context,
            locales.aiJobStepFilter,
            Symbols.lyrics,
            steps,
            _filter.steps,
            _filter.excludeSteps,
            _filter.setSteps,
          ),
        ],
      ),
    );
  }

  /// Creates the chip, which chooses the [selected] values of the [options]
  /// in a dialog, which also excludes them, and passes them to [onChanged].
  Widget _chip(
    BuildContext context,
    String label,
    IconData icon,
    List<SelectOption> options,
    Set<int> selected,
    bool excluded,
    void Function(Iterable<int> values, {bool exclude}) onChanged,
  ) {
    var active = selected.isNotEmpty;
    return FilterTagChip(
      label: label,
      icon: icon,
      active: active,
      excluded: excluded,
      value: active ? '${selected.length}' : null,
      onCleared: () => onChanged(const []),
      onPressed: () async {
        var result = await showDialog<(List<dynamic>, bool)>(
          barrierDismissible: false,
          context: context,
          builder: (context) => AsyncSelectListDialog(
            loadData: ({filter, offset, take}) async {
              var text = filter?.toLowerCase() ?? '';
              var shown = options
                  .where((option) => option.label.toLowerCase().contains(text))
                  .toList();
              return ModelList(shown, 0, shown.length);
            },
            initialSelected: selected.toList(),
            initialExcluded: excluded,
          ),
        );
        if (result != null) {
          onChanged(result.$1.cast<int>(), exclude: result.$2);
        }
      },
    );
  }
}
