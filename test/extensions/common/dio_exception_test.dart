import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

void main() {
  Future<int> fail(int status) async {
    final options = RequestOptions();
    throw DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: status),
    );
  }

  test('only an unknown endpoint gives no result', () async {
    expect(await nullIfNotFound(() async => 1), 1);
    expect(await nullIfNotFound(() => fail(404)), isNull);
    expect(nullIfNotFound(() => fail(500)), throwsA(isA<DioException>()));
  });
}
