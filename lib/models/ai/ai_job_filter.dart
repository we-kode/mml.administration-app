import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/types/ai/ai_job_state.dart';
import 'package:mml_admin/types/ai/ai_job_step.dart';

/// Filter of the AI jobs by their states and steps. Empty sets do not filter.
/// An excluded set shows the jobs in the other states or steps.
class AiJobFilter extends Subfilter {
  final Set<int> _states = {};
  final Set<int> _steps = {};
  bool _excludeStates = false;
  bool _excludeSteps = false;

  /// Chosen states, see [AiJobState].
  Set<int> get states => Set.unmodifiable(_states);

  /// Chosen steps, see [AiJobStep].
  Set<int> get steps => Set.unmodifiable(_steps);

  /// Whether the jobs in the chosen [states] are hidden instead of shown.
  bool get excludeStates => _excludeStates;

  /// Whether the jobs in the chosen [steps] are hidden instead of shown.
  bool get excludeSteps => _excludeSteps;

  /// States of the shown jobs, which the server filters by.
  Set<int> get shownStates => _shown(_states, _excludeStates, AiJobState.all);

  /// Steps of the shown jobs, which the server filters by.
  Set<int> get shownSteps => _shown(_steps, _excludeSteps, AiJobStep.all);

  /// Whether every state or every step is excluded, so no job is shown.
  bool get showsNone =>
      (_excludeStates && shownStates.isEmpty) ||
      (_excludeSteps && shownSteps.isEmpty);

  /// Whether a state or a step is chosen.
  bool get isActive => _states.isNotEmpty || _steps.isNotEmpty;

  /// Shows only jobs in one of the [states] or, if [exclude], in none of
  /// them.
  void setStates(Iterable<int> states, {bool exclude = false}) {
    _states
      ..clear()
      ..addAll(states);
    _excludeStates = exclude && _states.isNotEmpty;
    notifyListeners();
  }

  /// Shows only jobs in one of the [steps] or, if [exclude], in none of
  /// them.
  void setSteps(Iterable<int> steps, {bool exclude = false}) {
    _steps
      ..clear()
      ..addAll(steps);
    _excludeSteps = exclude && _steps.isNotEmpty;
    notifyListeners();
  }

  /// Shows all jobs again.
  void clear() {
    _states.clear();
    _steps.clear();
    _excludeStates = false;
    _excludeSteps = false;
    notifyListeners();
  }

  static Set<int> _shown(Set<int> chosen, bool exclude, List<int> all) =>
      exclude ? {...all}.difference(chosen) : chosen;
}
