import 'package:mml_admin/models/subfilter.dart';

/// Filter of the AI jobs.
class AiJobFilter extends Subfilter {
  /// Whether only failed jobs are shown.
  bool _failedOnly = false;

  /// Whether only failed jobs are shown.
  bool get failedOnly => _failedOnly;

  /// Shows only failed jobs or all jobs.
  set failedOnly(bool value) {
    _failedOnly = value;
    notifyListeners();
  }
}
