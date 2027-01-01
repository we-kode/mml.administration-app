import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/view_only.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';

/// Returns the values of the fields and controls below the [context].
List<Object?> formValues(BuildContext? context) {
  var values = <Object?>[];
  void visit(Element element) {
    var widget = element.widget;
    if (widget is ViewOnly) {
      return;
    } else if (widget is SelectionChecklist) {
      values.add(SelectionChecklist.valueOf(element as StatefulElement));
      return;
    } else if (element is StatefulElement && element.state is FormFieldState) {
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

  context?.visitChildElements(visit);
  return values;
}

/// Returns the error of the first invalid field below the [context] without
/// showing it.
String? firstFormError(BuildContext? context) {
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

  context?.visitChildElements(visit);
  return error;
}

/// Returns the fields below the [context].
List<FormFieldState> formFields(BuildContext context) {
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
