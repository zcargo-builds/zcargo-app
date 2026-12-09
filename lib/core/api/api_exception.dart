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
      // Supabase يرجع {code: 422, error_code: 'user_already_exists', msg: '...'}
      // وليس {code: 'x', message: 'y'}؛ بدون هذا تصير كل أخطائه «حصلت مشكلة».
      final code =
          (body['error'] ?? body['error_code'] ?? body['code'] ?? 'unknown_error').toString();
      final message =
          (body['message'] ?? body['msg'] ?? body['error_description'] ?? code).toString();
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
  /// رسالة عربية واضحة لأخطاء الدخول والتسجيل بدل نص الخادم الإنجليزي.
  String get authMessageAr {
    final c = code.toLowerCase();
    final m = message.toLowerCase();
    if (c == 'invalid_credentials' || m.contains('invalid login')) {
      return 'البريد أو كلمة السر غلط. راجعهم وجرّب تاني.';
    }
    if (c == 'email_not_confirmed' || m.contains('not confirmed')) {
      return 'لازم تأكّد بريدك الأول. افتح رسالة التأكيد اللي وصلتك وبعدها سجّل دخول.';
    }
    if (c == 'user_already_exists' || m.contains('already registered')) {
      return 'البريد ده مسجّل قبل كده. جرّب تسجّل دخول أو استعد كلمة السر.';
    }
    if (c == 'weak_password' || m.contains('password should')) {
      return 'كلمة السر ضعيفة. استخدم ٨ أحرف على الأقل.';
    }
    if (isRateLimited) return 'محاولات كتير. استنى دقيقة وجرّب تاني.';
    if (statusCode == null && (c.contains('network') || c.contains('timeout') || c.contains('connection') || c.contains('unknown'))) {
      return 'مفيش اتصال بالخادم. اتأكد من الإنترنت وجرّب تاني.';
    }
    // رسالة فاضية أو كود خام مش حاجة تتقرأ للعميل.
    if (message.trim().isEmpty || message == code) {
      return 'حصلت مشكلة. جرّب تاني بعد شوية.';
    }
    return message;
  }

  bool get isRateLimited => statusCode == 429 || code == '429' || code == 'over_email_send_rate_limit';

  @override
  String toString() =>
      'ApiException($code${statusCode != null ? ' $statusCode' : ''}): $message';
}
