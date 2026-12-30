import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/common/api.dart';

/// Api, which records the last request and answers with one page of groups.
class _Api extends Fake implements ApiService {
  String? method;
  Map<String, dynamic>? query;
  Object? body;
  String? contentType;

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
    method = options?.method;
    contentType = options?.contentType;
    query = queryParameters;
    body = data;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data:
          {
                'items': [
                  {'id': 'g1', 'name': 'A', 'isDefault': false},
                ],
                'totalCount': 5,
              }
              as T,
    );
  }
}

void main() {
  test('a page is loaded with its filter and placed at its offset', () async {
    final api = _Api();

    final page = await api.page(
      '/identity/group',
      Group.fromJson,
      filter: 'a',
      offset: 2,
      take: 1,
    );

    expect(api.method, 'GET');
    expect(api.query, {'filter': 'a', 'skip': 2, 'take': 1});
    expect(page.length, 5);
    expect(page[1], isNull);
    expect((page[2] as Group).name, 'A');
  });

  test('a page filtered with a body is posted', () async {
    final api = _Api();

    await api.page(
      '/identity/client/list',
      Group.fromJson,
      method: 'POST',
      data: {'groups': []},
    );

    expect(api.method, 'POST');
    expect(api.body, {'groups': []});
  });

  test('the method helpers keep the other options', () async {
    final api = _Api();

    await api.post(
      '/x',
      options: Options(contentType: Headers.jsonContentType),
    );

    expect(api.method, 'POST');
    expect(api.contentType, Headers.jsonContentType);
  });
}
