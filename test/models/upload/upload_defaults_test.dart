import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';

void main() {
  test('reads the default cover', () {
    var defaults = UploadDefaults.fromJson({
      'cover': true,
      'title': true,
      'coverId': 'c1',
      'coverFileName': 'c1.jpg',
    });

    expect(defaults.cover, isTrue);
    expect(defaults.title, isTrue);
    expect(defaults.coverId, 'c1');
    expect(defaults.coverFileName, 'c1.jpg');
  });

  test('older servers return no default cover', () {
    var defaults = UploadDefaults.fromJson({'cover': true, 'title': false});

    expect(defaults.coverId, isNull);
  });
}
