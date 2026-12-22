import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../result/result.dart';
import 'api_exception.dart';

/// مصدر التوكين (يُقرأ من التخزين الآمن).
typedef TokenProvider = Future<String?> Function();

/// محاولة تجديد الجلسة. ترجع true إذا نجح التجديد.
typedef TokenRefresher = Future<bool> Function();

/// عميل الـAPI الوحيد في التطبيق: يضيف التوكين، ويعيد المحاولة عند 401،
/// ويحوّل كل خطأ إلى [ApiException]، ويضيف Idempotency-Key للمسارات المالية.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenProvider tokenProvider,
    Dio? dio,
    this.onUnauthorized,
    this.maxAttempts = 3,
  })  : _tokenProvider = tokenProvider,
        _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      validateStatus: (status) => status != null && status < 400,
    );
  }

  final Dio _dio;
  final TokenProvider _tokenProvider;
  final TokenRefresher? onUnauthorized;
  final int maxAttempts;

  Dio get dio => _dio;

  Future<Result<Map<String, dynamic>>> getJson(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<Result<Map<String, dynamic>>> postJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) =>
      _send(() => _dio.post<dynamic>(path, data: body, options: _options(idempotencyKey)));

  Future<Result<Map<String, dynamic>>> patchJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) =>
      _send(() => _dio.patch<dynamic>(path, data: body, options: _options(idempotencyKey)));

  Future<Result<Map<String, dynamic>>> putJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) =>
      _send(() => _dio.put<dynamic>(path, data: body, options: _options(idempotencyKey)));

  /// بايتات خام (صور/ملفات) من نفس أصل الـAPI — تمر بنفس التوكين وإعادة المحاولة.
  Future<Result<Uint8List>> getBytes(String path) async {
    final token = await _tokenProvider();
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
    try {
      final res = await _dio.get<List<int>>(
        path,
        options: Options(responseType: ResponseType.bytes),
      );
      final data = res.data;
      if (data == null) return Err(ApiException.network('empty_body'));
      return Success(Uint8List.fromList(data));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null) return Err(ApiException.network(e.message ?? 'network_unavailable'));
      return Err(ApiException.fromBody(e.response?.data, status));
    }
  }

  Future<Result<Map<String, dynamic>>> deleteJson(String path) =>
      _send(() => _dio.delete<dynamic>(path));

  Options _options(String? idempotencyKey) => Options(
        headers: {
          if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey,
        },
      );

  Future<Result<Map<String, dynamic>>> _send(
    Future<Response<dynamic>> Function() run, {
    bool isRetry = false,
  }) async {
    final token = await _tokenProvider();
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }

    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final res = await run();
        final data = res.data;
        // DELETE/204 غالباً بدون جسم — نعدّه نجاحاً فاضيًا.
        if (data == null || data == '') return Success(<String, dynamic>{});
        if (data is Map<String, dynamic>) return Success(data);
        if (data is Map) return Success(Map<String, dynamic>.from(data));
        return Success(<String, dynamic>{'data': data});
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        // 401: جرّب تجديد الجلسة مرة واحدة ثم أعد الطلب.
        if (status == 401 && !isRetry && onUnauthorized != null) {
          final refreshed = await onUnauthorized!.call();
          if (refreshed) {
            final newToken = await _tokenProvider();
            if (newToken != null && newToken.isNotEmpty) {
              _dio.options.headers['Authorization'] = 'Bearer $newToken';
            }
            return _send(run, isRetry: true);
          }
          return Err(ApiException.fromBody(e.response?.data, status));
        }
        final retriable = e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            (status != null && status >= 500);
        if (retriable && attempt < maxAttempts) {
          await Future<void>.delayed(Duration(milliseconds: 400 * attempt * attempt));
          continue;
        }
        if (status == null) return Err(ApiException.network(e.message ?? 'network_unavailable'));
        return Err(ApiException.fromBody(e.response?.data, status));
      }
    }
  }
}
