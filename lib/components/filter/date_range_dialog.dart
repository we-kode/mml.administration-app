import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Shows a dialog to select a range of days up to today, starting with the
/// [initial] range. Returns null if the dialog was canceled.
Future<DateTimeRange?> showDateRangeDialog(
  BuildContext context, {
  DateTimeRange? initial,
}) => showDialog<DateTimeRange>(
  context: context,
  builder: (context) => DateRangeDialog(initial: initial),
);

/// Dialog with a calendar to select a range of days up to today, which looks
/// like the other dialogs of the app. It closes with the selected range.
class DateRangeDialog extends StatefulWidget {
  /// The range selected first.
  final DateTimeRange? initial;

  /// Initializes the dialog.
  const DateRangeDialog({super.key, this.initial});

  @override
  State<DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<DateRangeDialog> {
  late List<DateTime?> _dates = [?widget.initial?.start, ?widget.initial?.end];

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var dates = _dates.nonNulls;
    return AlertDialog(
      content: SizedBox(
        width: _width,
        height: _height,
        child: CalendarDatePicker2(
          config: CalendarDatePicker2Config(
            calendarType: CalendarDatePicker2Type.range,
            lastDate: DateTime.now(),
          ),
          value: _dates,
          onValueChanged: (values) => setState(() => _dates = values),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(locales.cancel),
        ),
        DialogPrimaryButton(
          label: locales.apply,
          onPressed: dates.isEmpty
              ? null
              : () => Navigator.of(
                  context,
                ).pop(DateTimeRange(start: dates.first, end: dates.last)),
        ),
      ],
    );
  }
}

/// Width of the calendar (24rem).
const double _width = WkdSpace.s4 * 24;

/// Height of the calendar with six weeks (22rem).
const double _height = WkdSpace.s4 * 22;
