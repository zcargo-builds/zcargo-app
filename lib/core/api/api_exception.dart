/// خطأ موحّد قادم من الـAPI أو من الشبكة.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details = const <dynamic>[],
  });

  final String code;
  final String message;
  final int? statusCode;
  final List<dynamic> details;

  factory ApiException.network([String message = 'network_unavailable']) =>
      ApiException(code: 'network_unavailable', message: message);

  factory ApiException.fromBody(Object? body, int? statusCode) {
    if (body is Map) {
      final code = (body['error'] ?? body['code'] ?? 'unknown_error').toString();
      final message = (body['message'] ?? code).toString();
      final details = body['details'];
      return ApiException(
        code: code,
        message: message,
        statusCode: statusCode,
        details: details is List ? details : const <dynamic>[],
      );
    }
    return ApiException(
      code: 'unknown_error',
      message: body?.toString() ?? 'unknown_error',
      statusCode: statusCode,
    );
  }

  bool get isUnauthorized => statusCode == 401 || code == 'unauthorized';
  bool get isForbidden => statusCode == 403 || code == 'forbidden';

  /// 429 من الخادم (Supabase أو الـAPI) — حد الإرسال أو الطلبات.
  bool get isRateLimited => statusCode == 429 || code == '429' || code == 'over_email_send_rate_limit';

  @override
  String toString() =>
      'ApiException($code${statusCode != null ? ' $statusCode' : ''}): $message';
}
