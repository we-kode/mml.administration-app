import 'dart:io';

import 'package:dio/dio.dart';

/// Status of the response of a failed request.
extension DioExceptionStatus on DioException {
  /// Whether the server does not know the requested object or endpoint, e.g.
  /// because it is older than the app.
  bool get isNotFound => response?.statusCode == HttpStatus.notFound;
}

/// Returns the result of [load] or null, if the server does not know the
/// requested object or endpoint.
Future<T?> nullIfNotFound<T>(Future<T> Function() load) async {
  try {
    return await load();
  } on DioException catch (e) {
    if (e.isNotFound) {
      return null;
    }
    rethrow;
  }
}
