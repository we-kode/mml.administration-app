import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/account/session.dart';

void main() {
  test('parses a session', () {
    var session = Session.fromJson({
      'id': 'a',
      'deviceInfo': 'Windows 11 (windows) · 4.1.0',
      'createdAt': '2026-11-30T10:00:00+00:00',
      'lastActivity': '2026-11-30T11:00:00+00:00',
      'isCurrent': true,
    });

    expect(session.id, 'a');
    expect(session.deviceInfo, 'Windows 11 (windows) · 4.1.0');
    expect(session.createdAt, DateTime.utc(2026, 11, 30, 10));
    expect(session.lastActivity, DateTime.utc(2026, 11, 30, 11));
    expect(session.isCurrent, isTrue);
  });

  test('parses a session without device and dates', () {
    var session = Session.fromJson({'id': 'a', 'isCurrent': false});

    expect(session.deviceInfo, isNull);
    expect(session.createdAt, isNull);
    expect(session.lastActivity, isNull);
    expect(session.isCurrent, isFalse);
  });
}
