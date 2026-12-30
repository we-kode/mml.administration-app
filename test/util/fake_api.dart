import 'package:dio/dio.dart';
import 'package:mml_admin/services/common/api.dart';

/// Request sent to a [FakeApi].
typedef FakeRequest = ({
  String path,
  Object? data,
  Map<String, dynamic>? query,
});

/// Api, which answers with the status and data of the [answers] by path, by
/// default with an empty list.
class FakeApi implements ApiService {
  /// The sent requests.
  final List<FakeRequest> requests = [];

  /// Status and data by the path of the request.
  final Map<String, (int, Object?)> answers = {};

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
    requests.add((
      path: path,
      data: data,
      query: ApiService.withoutEmpty(queryParameters),
    ));
    var (status, answer) =
        answers[path] ?? (200, {'items': [], 'totalCount': 0});
    var options = RequestOptions(path: path);
    var response = Response<T>(
      requestOptions: options,
      statusCode: status,
      data: answer as T,
    );
    if (status >= 400) {
      throw DioException(requestOptions: options, response: response);
    }
    return response;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
