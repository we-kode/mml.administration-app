import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/records/edit.dart';

const _channel = MethodChannel('plugins.flutter.io/file_selector');

List<MethodCall> _mockPicker(List<String>? paths) {
  final calls = <MethodCall>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async {
        calls.add(call);
        return paths;
      });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null),
  );
  return calls;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  RecordEditViewModel createViewModel() =>
      RecordEditViewModel()
        ..locales = lookupAppLocalizations(const Locale('en'));

  test('pickCover stores the bytes of the picked image', () async {
    final folder = await Directory.systemTemp.createTemp('mml_cover_');
    addTearDown(() => folder.delete(recursive: true));
    final bytes = Uint8List.fromList([1, 2, 3]);
    final cover = await File('${folder.path}/cover.png').writeAsBytes(bytes);
    final calls = _mockPicker([cover.path]);
    final vm = createViewModel()..coverRemoved = true;

    await vm.pickCover();

    expect(vm.newCover, bytes);
    expect(vm.coverRemoved, isFalse);
    expect(calls.single.method, 'openFile');
    final groups = calls.single.arguments['acceptedTypeGroups'] as List;
    expect(groups.single['extensions'], ['jpg', 'jpeg', 'png']);
  });

  test('pickCover keeps the current cover when picking is canceled', () async {
    _mockPicker(null);
    final vm = createViewModel()..coverRemoved = true;

    await vm.pickCover();

    expect(vm.newCover, isNull);
    expect(vm.coverRemoved, isTrue);
  });
}
