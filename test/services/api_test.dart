import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/api.dart';

void main() {
  test('query parameters without value are left out', () {
    expect(
      ApiService.withoutEmpty({'filter': null, 'skip': null, 'take': 100}),
      {'take': 100},
    );
    expect(ApiService.withoutEmpty(null), isNull);
  });
}
