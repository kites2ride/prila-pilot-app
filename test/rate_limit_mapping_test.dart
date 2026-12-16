import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/network/api_client.dart';

DioException _http(int status, {Map<String, dynamic>? body, Map<String, List<String>>? headers}) {
  final req = RequestOptions(path: '/auth/otp/request');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: status, data: body, headers: Headers.fromMap(headers ?? {})),
  );
}

void main() {
  test('HTTP 429 keeps its status and exposes the Retry-After seconds', () {
    final f = mapDioError(
      _http(
        429,
        body: {
          'ok': false,
          'error': {'code': 'RATE_LIMITED', 'message': 'Too many requests. Please slow down.'},
        },
        headers: {
          'retry-after': ['42'],
        },
      ),
    );
    expect(f, isA<ServerFailure>());
    expect(f.statusCode, 429);
    expect((f as ServerFailure).retryAfter, const Duration(seconds: 42));
  });

  test('429 without a usable Retry-After has no retryAfter', () {
    final f = mapDioError(_http(429, headers: {'retry-after': ['soon']}));
    expect(f.statusCode, 429);
    expect((f as ServerFailure).retryAfter, isNull);
  });
}
