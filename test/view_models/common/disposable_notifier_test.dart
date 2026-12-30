import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

class _Notifier extends ChangeNotifier with DisposableNotifier {}

void main() {
  test('notifies its listeners only until it was disposed', () {
    var changes = 0;
    var notifier = _Notifier()..addListener(() => changes++);

    notifier.notifyListeners();
    notifier.dispose();
    notifier.notifyListeners();

    expect(changes, 1);
  });
}
