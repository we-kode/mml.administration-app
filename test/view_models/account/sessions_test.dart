import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/account/session.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/view_models/settings/sessions.dart';

/// Serves fixed sessions and records the ended ones.
class FakeAuthService implements AuthService {
  final List<String> ended = [];
  bool allEnded = false;
  int logouts = 0;

  @override
  Future<List<Session>> getSessions() async => [
    Session(id: 'current', isCurrent: true),
    Session(id: 'other', deviceInfo: 'macOS (macos) · 4.1.0'),
  ];

  @override
  Future<void> endSession(String id) async => ended.add(id);

  @override
  Future<void> endAllSessions() async => allEnded = true;

  @override
  Future logout() async => logouts++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeAuthService service;
  late SessionsViewModel vm;

  setUp(() async {
    service = FakeAuthService();
    vm = SessionsViewModel(service: service);
    await vm.init();
  });

  /// Shows a dialog that runs [action] with the dialog context and confirms
  /// the following confirmation dialog.
  Future<void> runConfirmed(
    WidgetTester tester,
    Future<void> Function(BuildContext context) action,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog(
              context: context,
              builder: (context) => TextButton(
                onPressed: () => action(context),
                child: const Text('run'),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('run'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
  }

  test('loads the sessions', () {
    expect(vm.sessions.map((s) => s.id), ['current', 'other']);
  });

  testWidgets('ending another session keeps the admin logged in', (
    tester,
  ) async {
    await runConfirmed(tester, (context) => vm.end(context, vm.sessions[1]));

    expect(service.ended, ['other']);
    expect(vm.sessions.map((s) => s.id), ['current']);
    expect(service.logouts, 0);
  });

  testWidgets('ending the current session logs out locally', (tester) async {
    await runConfirmed(tester, (context) => vm.end(context, vm.sessions[0]));

    expect(service.ended, isEmpty);
    expect(service.logouts, 1);
    expect(find.text('run'), findsNothing);
  });

  testWidgets('logout on all devices ends all sessions and logs out', (
    tester,
  ) async {
    await runConfirmed(tester, vm.logoutAllDevices);

    expect(service.allEnded, isTrue);
    expect(service.logouts, 1);
  });
}
