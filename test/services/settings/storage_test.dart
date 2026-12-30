import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/services/settings/storage.dart';

class _Stopper extends StatefulWidget {
  const _Stopper();

  @override
  State<_Stopper> createState() => _StopperState();
}

class _StopperState extends State<_Stopper> {
  @override
  void dispose() {
    StorageService.getInstance().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  final service = StorageService.getInstance();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  tearDown(() => service.status.value = null);

  testWidgets(
    'stopping while a screen is disposed does not rebuild listeners',
    (tester) async {
      service.status.value = StorageStatus(storages: []);
      Widget banner() => ValueListenableBuilder<StorageStatus?>(
        valueListenable: service.status,
        builder: (context, status, _) => const SizedBox.shrink(),
      );

      await tester.pumpWidget(Column(children: [const _Stopper(), banner()]));
      await tester.pumpWidget(Column(children: [banner()]));

      expect(tester.takeException(), isNull);
    },
  );

  test('forgets the last usage on the next start', () async {
    service.status.value = StorageStatus(storages: []);
    service.stop();

    service.start();
    service.stop();
    await Future<void>.delayed(Duration.zero);

    expect(service.status.value, isNull);
  });

  testWidgets('starting while a screen is built does not rebuild listeners', (
    tester,
  ) async {
    service.status.value = StorageStatus(storages: []);
    service.stop();

    await tester.pumpWidget(
      Column(
        children: [
          ValueListenableBuilder<StorageStatus?>(
            valueListenable: service.status,
            builder: (context, status, _) => const SizedBox.shrink(),
          ),
          Builder(
            builder: (context) {
              service.start();
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
    service.stop();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(service.status.value, isNull);
  });
}
