import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/components/dialogs/discard_dialog.dart';
import 'package:mml_admin/components/forms/form_route.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/forms/step_indicator.dart';
import 'package:mml_admin/components/forms/view_only.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';

/// Content of a side sheet with a form: a header with the close button, the
/// [title], further [actions] and the save button followed by the scrollable
/// [child] or, if set, the [tabs]. The save button is enabled once the admin
/// changed a value of the form and every field is valid; otherwise its
/// tooltip names the reason. Closing the form or the app asks to discard such
/// changes.
class FormPane extends StatefulWidget {
  /// Title of the form.
  final String title;

  /// The form, if the pane has no [tabs].
  final Widget? child;

  /// Labels and contents of the tabs. All tabs stay built, so a surrounding
  /// [Form] validates the fields of every tab. A [SelectionChecklist] as
  /// content takes the whole height of the tab. After saving, the first tab
  /// with an invalid field is shown.
  final List<(Tab, Widget)> tabs;

  /// Whether the save button leads to the next tab until the last tab is
  /// shown, like the steps of a wizard. The fields of a tab must be valid to
  /// go on.
  final bool stepped;

  /// Saves the form. Null disables the save button. While a returned future
  /// runs, the button shows the progress and the form can not be saved again.
  final FutureOr<void> Function()? onSave;

  /// Closes the form without saving. Null disables closing.
  final VoidCallback? onClose;

  /// Further actions shown before the save button.
  final List<Widget> actions;

  /// Label of the save button, the save label by default.
  final String? saveLabel;

  /// Whether the form only shows data, which hides the save button.
  final bool readOnly;

  /// Content shown below the header, e.g. the controls of a player.
  final Widget? headerBottom;

  /// Saves the form before the last step and keeps it open, offered from the
  /// second step on, if [stepped].
  final VoidCallback? onSaveNow;

  /// Whether the save button waits for a change of the admin. Forms, which
  /// confirm a state instead of changed fields, turn it off.
  final bool requireChange;

  /// Names of the steps of a wizard, whose steps the form changes itself,
  /// e.g. after creating something. Like [stepped] tabs, the steps are shown
  /// below the header and the save button in the bar at the bottom.
  final List<String> steps;

  /// Index of the current step of the [steps].
  final int currentStep;

  /// Whether the form takes the keyboard focus when it opens. Forms, which
  /// show the row chosen in a list, leave it in the list.
  final bool autofocus;

  /// Whether the [child] takes the whole height and scrolls itself, like a
  /// list.
  final bool fill;

  /// Notifies directly after fields got new values from the server, which are
  /// no changes of the admin.
  final Listenable? reloads;

  /// Returns whether the form has unsaved values, for forms, which keep them,
  /// when they are left. Then only closing the form asks to discard them.
  final bool Function()? hasUnsaved;

  /// Marks the form around the [context] as changed, for changes the form
  /// cannot see in its fields, like a chosen image.
  static void markChanged(BuildContext context) =>
      context.findAncestorStateOfType<_FormPaneState>()?._markChanged();

  /// Initializes the pane.
  const FormPane({
    super.key,
    required this.title,
    this.child,
    this.tabs = const [],
    this.stepped = false,
    this.onSave,
    this.onClose,
    this.actions = const [],
    this.saveLabel,
    this.readOnly = false,
    this.headerBottom,
    this.onSaveNow,
    this.requireChange = true,
    this.autofocus = true,
    this.fill = false,
    this.steps = const [],
    this.reloads,
    this.hasUnsaved,
    this.currentStep = 0,
  });

  @override
  State<FormPane> createState() => _FormPaneState();
}

class _FormPaneState extends State<FormPane> with TickerProviderStateMixin {
  TabController? _controller;
  List<GlobalKey> _tabKeys = [];
  bool _dirty = false;
  bool _saving = false;
  SidePaneController? _pane;
  FormRoute? _route;

  /// Error of the first invalid field or null, if all fields are valid.
  String? _invalid;

  /// Values of the fields before the first change of the admin.
  List<Object?>? _baseline;

  /// Number of changes the form cannot see in its fields.
  int _changes = 0;

  bool _checkScheduled = false;
  bool _checkAgain = false;
  final GlobalKey _content = GlobalKey();
  late final AppLifecycleListener _lifecycle;
  bool _exitRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pane = Provider.of<SidePaneController?>(context, listen: false);
    var route = ModalRoute.of(context);
    if (route != _route) {
      _route?.saves.removeListener(_onSaved);
      _route = route is FormRoute ? route : null;
      _route?.saves.addListener(_onSaved);
    }
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _takeBaseline();
    } else if (event is PointerUpEvent) {
      // Menus, e.g. of a DropdownMenu, apply the chosen entry a frame later.
      _scheduleCheck(again: true);
    }
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      _takeBaseline();
    }
    _scheduleCheck();
    Future.delayed(_textDelay, _scheduleCheck);
    return false;
  }

  void _markChanged() {
    _takeBaseline();
    _changes++;
    _scheduleCheck();
  }

  /// Takes the new values as unchanged, if the admin changed nothing before,
  /// and checks, whether the fields are valid with them.
  void _onReloaded() {
    if (_dirty || _baseline == null) {
      _scheduleCheck();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _onSaved();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _onSaved() {
    _baseline = _values();
    _check();
  }

  /// Keeps the values of the fields before the first change of the admin.
  void _takeBaseline() {
    if (_baseline != null || widget.readOnly || !mounted) {
      return;
    }

    var values = _values();
    if (values.length > 1) {
      _baseline = values;
    }
  }

  void _scheduleCheck({bool again = false}) {
    _checkAgain |= again;
    if (_checkScheduled || !mounted) {
      return;
    }

    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (mounted) {
        _check();
        if (_checkAgain) {
          _checkAgain = false;
          _scheduleCheck();
        }
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Updates whether the admin changed a value and whether all fields are
  /// valid.
  void _check() {
    var baseline = _baseline;
    var dirty =
        !widget.readOnly &&
        baseline != null &&
        !listEquals(baseline, _values());
    var invalid = baseline != null || !widget.requireChange
        ? _firstError()
        : null;
    var asks = dirty && widget.hasUnsaved == null;
    _pane?.dirty.value = asks;
    _route?.dirty = asks;
    if (dirty != _dirty || invalid != _invalid) {
      setState(() {
        _dirty = dirty;
        _invalid = invalid;
      });
    }
  }

  /// Returns the values of the fields and controls of the form.
  List<Object?> _values() {
    var values = <Object?>[_changes];
    void visit(Element element) {
      var widget = element.widget;
      if (widget is ViewOnly) {
        return;
      } else if (widget is SelectionChecklist) {
        values.add(SelectionChecklist.valueOf(element as StatefulElement));
        return;
      } else if (element is StatefulElement &&
          element.state is FormFieldState) {
        values.add((element.state as FormFieldState).value?.toString());
      } else if (widget is EditableText) {
        values.add(widget.controller.text);
      } else if (widget is Switch) {
        values.add(widget.value);
      } else if (widget is Checkbox) {
        values.add(widget.value);
      } else if (widget is SegmentedButton) {
        values.add(widget.selected.join(','));
      } else if (widget is ChoiceChip) {
        values.add(widget.selected);
      } else if (widget is FilterChip) {
        values.add(widget.selected);
      } else if (widget is InputChip) {
        values.add(widget.label.toString());
      } else if (widget is Slider) {
        values.add(widget.value);
      }
      element.visitChildren(visit);
    }

    _content.currentContext?.visitChildElements(visit);
    return values;
  }

  /// Returns the error of the first invalid field without showing it.
  String? _firstError() {
    String? error;
    void visit(Element element) {
      if (error != null) {
        return;
      }

      if (element is StatefulElement && element.state is FormFieldState) {
        // The validators expect the type of their field.
        dynamic field = element.widget;
        if (field.enabled as bool) {
          error =
              field.validator?.call((element.state as FormFieldState).value)
                  as String?;
        }
      }
      element.visitChildren(visit);
    }

    _content.currentContext?.visitChildElements(visit);
    return error;
  }

  bool get _hasUnsaved => widget.hasUnsaved?.call() ?? _dirty;

  /// Closes the form after the admin agreed to discard unsaved changes.
  Future<void> _close() async {
    if (_hasUnsaved && !await showDiscardDialog(context)) {
      return;
    }

    _pane?.dirty.value = false;
    _route?.dirty = false;
    widget.onClose?.call();
  }

  /// Keeps the app open, if the admin keeps unsaved changes.
  Future<AppExitResponse> _onExitRequested() async {
    if (!_hasUnsaved) {
      return AppExitResponse.exit;
    }
    if (_exitRequested) {
      return AppExitResponse.cancel;
    }

    _exitRequested = true;
    try {
      return await showDiscardDialog(context)
          ? AppExitResponse.exit
          : AppExitResponse.cancel;
    } finally {
      _exitRequested = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onExitRequested: _onExitRequested);
    _updateTabs();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
    widget.reloads?.addListener(_onReloaded);
    if (!widget.requireChange) {
      _scheduleCheck();
    }
  }

  @override
  void didUpdateWidget(FormPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloads != widget.reloads) {
      oldWidget.reloads?.removeListener(_onReloaded);
      widget.reloads?.addListener(_onReloaded);
    }
    if (oldWidget.tabs.length != widget.tabs.length) {
      _updateTabs();
    }
    // A new step or a read-only form starts without changes.
    if (oldWidget.currentStep != widget.currentStep ||
        oldWidget.readOnly != widget.readOnly) {
      _baseline = null;
      _scheduleCheck();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    widget.reloads?.removeListener(_onReloaded);
    _route?.saves.removeListener(_onSaved);
    _controller?.dispose();
    super.dispose();
  }

  void _updateTabs() {
    var length = widget.tabs.length;
    var index = _controller?.index ?? 0;
    _controller?.dispose();
    _controller = length < 2
        ? null
        : TabController(
            length: length,
            initialIndex: index.clamp(0, length - 1),
            vsync: this,
          );
    _controller?.addListener(() => setState(() {}));
    _tabKeys = List.generate(length, (_) => GlobalKey());
  }

  bool get _hasNextStep =>
      widget.stepped &&
      _controller != null &&
      _controller!.index < _controller!.length - 1;

  Future<void> _save() async {
    if (_hasNextStep) {
      var current = _tabKeys[_controller!.index].currentContext;
      var fields = current == null ? <FormFieldState>[] : _fields(current);
      var valid = fields.map((field) => field.validate()).every((ok) => ok);
      if (valid) {
        _controller!.animateTo(_controller!.index + 1);
      }
      return;
    }

    var saving = widget.onSave?.call();
    var invalid = _tabKeys.indexWhere(
      (key) =>
          key.currentContext != null &&
          _fields(key.currentContext!).any((field) => field.hasError),
    );
    if (invalid >= 0 && _controller != null) {
      _controller!.animateTo(invalid);
    }

    if (saving is Future) {
      setState(() => _saving = true);
      try {
        await saving;
      } finally {
        if (mounted) {
          setState(() => _saving = false);
        }
      }
    }
  }

  /// Returns the button, which saves the form or goes on to the next step,
  /// with the progress in its place while the form is saved.
  Widget _saveButton(AppLocalizations locales, VoidCallback? onSave) {
    var label = Text(
      _hasNextStep ? locales.next : widget.saveLabel ?? locales.save,
    );
    return FilledButton(
      onPressed: onSave,
      // The label keeps the width of the button.
      child: _saving
          ? Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, child: label),
                const SizedBox.square(
                  dimension: WkdSpace.s4,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            )
          : label,
    );
  }

  static List<FormFieldState> _fields(BuildContext context) {
    var fields = <FormFieldState>[];
    void visit(Element element) {
      if (element is StatefulElement && element.state is FormFieldState) {
        fields.add(element.state as FormFieldState);
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return fields;
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    var blocked = _hasNextStep
        ? null
        : _invalid ??
              (widget.requireChange && !_dirty ? locales.noChanges : null);
    var onSave = widget.onSave == null || blocked != null || _saving
        ? null
        : _save;
    var onClose = widget.onClose == null ? null : _close;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): ?onClose,
        ShortcutKeys.activator(LogicalKeyboardKey.keyS): ?(widget.readOnly
            ? null
            : onSave),
      },
      child: FocusScope(
        autofocus: widget.autofocus,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WkdSpace.s2,
                WkdSpace.s2,
                WkdSpace.s4,
                WkdSpace.s2,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Symbols.close),
                    tooltip: '${locales.cancel} (Esc)',
                  ),
                  const SizedBox(width: WkdSpace.s2),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isStepped)
                    Text(
                      locales.stepOf(
                        _controller!.index + 1,
                        _controller!.length,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    ...widget.actions,
                  if (!widget.readOnly && !_hasSteps) ...[
                    const SizedBox(width: WkdSpace.s2),
                    Tooltip(
                      message:
                          blocked ??
                          '${locales.save} (${ShortcutKeys.primary(locales)}+S)',
                      child: _saveButton(locales, onSave),
                    ),
                  ],
                ],
              ),
            ),
            ?widget.headerBottom,
            if (_hasSteps) ...[
              StepIndicator(
                steps: _isStepped
                    ? [for (var (tab, _) in widget.tabs) tab.text ?? '']
                    : widget.steps,
                current: _isStepped ? _controller!.index : widget.currentStep,
              ),
              const Divider(height: 1),
            ] else if (_controller != null)
              MouseDragScroll(
                child: TabBar(
                  controller: _controller,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [for (var (tab, _) in widget.tabs) tab],
                ),
              )
            else
              const Divider(height: 1),
            Expanded(
              key: _content,
              child: widget.tabs.isEmpty
                  ? _scrollable(
                      widget.child ?? const SizedBox.shrink(),
                      fill: widget.fill,
                    )
                  : IndexedStack(
                      index: _controller?.index ?? 0,
                      children: [
                        for (var i = 0; i < widget.tabs.length; i++)
                          KeyedSubtree(
                            key: _tabKeys[i],
                            child: _scrollable(widget.tabs[i].$2),
                          ),
                      ],
                    ),
            ),
            if (_hasSteps && !widget.readOnly)
              _stepBar(locales, onSave, blocked),
          ],
        ),
      ),
    );
  }

  /// Whether the tabs are shown as steps.
  bool get _isStepped => widget.stepped && _controller != null;

  /// Whether the form is a wizard with the step bar at the bottom.
  bool get _hasSteps => _isStepped || widget.steps.isNotEmpty;

  /// Returns the bar below the steps with going back, saving early and going
  /// on or saving.
  Widget _stepBar(
    AppLocalizations locales,
    VoidCallback? onSave,
    String? blocked,
  ) {
    // Steps, which the form changes itself, do not go back.
    var index = _controller?.index ?? 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WkdSpace.s4,
          vertical: WkdSpace.s3,
        ),
        child: Row(
          spacing: WkdSpace.s2,
          children: [
            if (index > 0)
              TextButton(
                onPressed: () => _controller!.animateTo(index - 1),
                child: Text(locales.stepBack),
              ),
            const Spacer(),
            if (index > 0 && widget.onSaveNow != null)
              TextButton(
                onPressed: _dirty ? widget.onSaveNow : null,
                child: Text(locales.saveNow),
              ),
            Tooltip(
              message: blocked ?? '',
              child: _saveButton(locales, onSave),
            ),
          ],
        ),
      ),
    );
  }

  /// Makes the [child] scrollable. A [SelectionChecklist] or a child, which
  /// should [fill] the form, scrolls itself and takes the whole height instead.
  Widget _scrollable(Widget child, {bool fill = false}) =>
      fill || child is SelectionChecklist
      ? Padding(padding: const EdgeInsets.all(WkdSpace.s6), child: child)
      : SingleChildScrollView(
          padding: const EdgeInsets.all(WkdSpace.s6),
          child: child,
        );
}

/// Time after a key press, after which the field shows the changed text.
const Duration _textDelay = Duration(milliseconds: 100);
