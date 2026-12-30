import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';

/// Api, which records the sent data.
class _Api extends Fake implements ApiService {
  dynamic sent;

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    sent = data;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
    );
  }
}

void main() {
  test('setting the groups of a livestream removes the other groups', () async {
    final api = _Api();

    await LivestreamService.withApi(api).setGroups('stream', ['kept']);

    // The server keeps groups listed as initial groups, which are not sent as
    // groups, so a removed group must not be sent as initial group.
    expect(api.sent, {
      'items': ['stream'],
      'groups': ['kept'],
      'initGroups': <String>[],
    });
  });
}
