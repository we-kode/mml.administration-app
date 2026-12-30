import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';

import '../../util/fake_api.dart';

void main() {
  test('accepts the formats of the server', () async {
    var api = FakeApi()
      ..answers['/media/upload/formats'] = (200, ['mp3', 'wav']);
    var formats = UploadFormatsService.withApi(api);

    await formats.refresh();

    expect(formats.supportsTagging.value, isTrue);
    expect(formats.accepts(r'C:\raw.files\A.WAV'), isTrue);
    expect(formats.accepts(r'C:\raw.wav\notes'), isFalse);
    expect(formats.accepts('a.wma'), isFalse);
  });

  test('older servers only accept MP3 files', () async {
    var api = FakeApi()..answers['/media/upload/formats'] = (404, null);
    var formats = UploadFormatsService.withApi(api);

    await formats.refresh();

    expect(formats.supportsTagging.value, isFalse);
    expect(formats.accepts('a.mp3'), isTrue);
    expect(formats.accepts('a.wav'), isFalse);
  });
}
