import 'package:dio/dio.dart';

import '../api/api_exception.dart';
import '../config/env.dart';
import '../result/result.dart';
import 'jwt.dart';
import 'token_store.dart';
import 'user_role.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.profileId,
    required this.role,
    this.email,
    this.companyId,
    this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String profileId;
  final UserRole role;
  final String? email;
  final String? companyId;
  final DateTime? expiresAt;
}

/// نتيجة محاولة تجديد التوكين: نجحت، أو رفضها الخادم، أو تعذّر الوصول للشبكة.
enum RefreshOutcome { ok, rejected, offline }

/// الشبكة غائبة أثناء بدء التشغيل: الجلسة المحفوظة تبقى، ولا تُعامل كخروج.
class AuthOfflineException implements Exception {
  const AuthOfflineException();
  @override
  String toString() => 'AuthOfflineException';
}

/// الدخول عبر Supabase Auth (بريد/كلمة سر) باستخدام anon key العام فقط.
/// لا تُستخدم مفاتيح الخدمة (service_role) في التطبيق إطلاقًا.
class AuthRepository {
  AuthRepository({required TokenStore tokens, Dio? dio})
      : _tokens = tokens,
        _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              validateStatus: (s) => s != null && s < 400,
            ));

  final TokenStore _tokens;
  final Dio _dio;

  bool get isConfigured => Env.hasSupabase;

  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    try {
      final res = await _dio.post<dynamic>(
        '${Env.supabaseUrl}/auth/v1/token',
        queryParameters: {'grant_type': 'password'},
        data: {'email': email, 'password': password},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'content-type': 'application/json',
        }),
      );
      return _sessionFrom(res.data);
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  /// إنشاء حساب جديد. قد ترجع جلسة مباشرة، أو null لو كان تأكيد البريد مطلوباً
  /// (حينها يدخل المستخدم بعد تأكيد بريده ويُجهَّز حسابه عند أول دخول).
  Future<Result<AuthSession?>> signUp({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    try {
      final res = await _dio.post<dynamic>(
        '${Env.supabaseUrl}/auth/v1/signup',
        data: {'email': email, 'password': password},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'content-type': 'application/json',
        }),
      );
      final data = res.data;
      if (data is Map && data['access_token'] == null) return const Success(null);
      final parsed = _sessionFrom(data);
      if (parsed.isSuccess) return Success<AuthSession?>(parsed.valueOrNull);
      return Err<AuthSession?>(parsed.errorOrNull ?? const ApiException(code: 'auth_bad_response', message: 'auth_bad_response'));
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  /// تجديد الجلسة باستخدام refresh_token. ترجع true عند النجاح.
  Future<bool> refreshSession() async =>
      await refreshOutcome() == RefreshOutcome.ok;

  /// يفرّق بين رفض الخادم (توكين منتهي/ملغى) وبين غياب الشبكة،
  /// لأن الأول يعني خروجاً حقيقياً والثاني يعني «جرّب لما يرجع الاتصال».
  Future<RefreshOutcome> refreshOutcome() async {
    if (!isConfigured) return RefreshOutcome.rejected;
    final refresh = await _tokens.readRefreshToken();
    if (refresh == null || refresh.isEmpty) return RefreshOutcome.rejected;
    try {
      final res = await _dio.post<dynamic>(
        '${Env.supabaseUrl}/auth/v1/token',
        queryParameters: {'grant_type': 'refresh_token'},
        data: {'refresh_token': refresh},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'content-type': 'application/json',
        }),
      );
      final result = _sessionFrom(res.data);
      return result.isSuccess ? RefreshOutcome.ok : RefreshOutcome.rejected;
    } on DioException catch (e) {
      return _isNetworkFailure(e) ? RefreshOutcome.offline : RefreshOutcome.rejected;
    }
  }

  bool _isNetworkFailure(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return true;
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        final detail = '${e.error ?? ''} ${e.message ?? ''}';
        return detail.contains('SocketException') ||
            detail.contains('Failed host lookup') ||
            detail.contains('Connection reset') ||
            detail.contains('ClientException');
    }
  }

  /// يرسل كود استعادة كلمة السر إلى البريد (Supabase recover).
  Future<Result<void>> requestPasswordReset(String email) async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    try {
      await _dio.post<dynamic>(
        '${Env.supabaseUrl}/auth/v1/recover',
        data: {'email': email},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'content-type': 'application/json',
        }),
      );
      return const Success(null);
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  /// يتحقق من كود الاستعادة ويرجع جلسة مؤقتة تسمح بتغيير كلمة السر.
  Future<Result<AuthSession>> verifyRecovery({required String email, required String token}) async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    try {
      final res = await _dio.post<dynamic>(
        '${Env.supabaseUrl}/auth/v1/verify',
        data: {'type': 'recovery', 'email': email, 'token': token},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'content-type': 'application/json',
        }),
      );
      return _sessionFrom(res.data);
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  /// يضع كلمة سر جديدة للجلسة الحالية (بعد التحقق من الكود).
  Future<Result<void>> updatePassword({required String accessToken, required String password}) async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    try {
      await _dio.put<dynamic>(
        '${Env.supabaseUrl}/auth/v1/user',
        data: {'password': password},
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'authorization': 'Bearer $accessToken',
          'content-type': 'application/json',
        }),
      );
      return const Success(null);
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  Future<void> signOut() => _tokens.clear();

  /// حذف مستخدم Supabase الحالي (يتطلب تفعيل «Allow users to delete their
  /// accounts» في لوحة Supabase Auth). يُستدعى بعد تنظيف بيانات الـAPI.
  Future<Result<void>> deleteAuthUser() async {
    if (!isConfigured) {
      return const Err(ApiException(
        code: 'auth_not_configured',
        message: 'SUPABASE_URL / SUPABASE_ANON_KEY غير مضبوطين',
      ));
    }
    final access = await _tokens.readAccessToken();
    if (access == null || access.isEmpty) {
      return const Err(ApiException(code: 'not_signed_in', message: 'not_signed_in'));
    }
    try {
      await _dio.delete<dynamic>(
        '${Env.supabaseUrl}/auth/v1/user',
        options: Options(headers: {
          'apikey': Env.supabaseAnonKey,
          'authorization': 'Bearer $access',
          'content-type': 'application/json',
        }),
      );
      return const Success(null);
    } on DioException catch (e) {
      return Err(ApiException.fromBody(e.response?.data, e.response?.statusCode));
    }
  }

  Future<AuthSession?> restore() async {
    final access = await _tokens.readAccessToken();
    if (access == null || access.isEmpty) return null;
    final claims = JwtClaims.parse(access);
    if (claims == null) return null;
    final expires = claims.expiresAt;
    if (expires != null && expires.isBefore(DateTime.now().toUtc())) {
      final outcome = await refreshOutcome();
      if (outcome == RefreshOutcome.offline) throw const AuthOfflineException();
      if (outcome == RefreshOutcome.rejected) return null;
      return restore();
    }
    return AuthSession(
      accessToken: access,
      refreshToken: await _tokens.readRefreshToken() ?? '',
      profileId: claims.subject ?? '',
      role: UserRole.fromApi(claims.apiRole),
      email: claims.email,
      companyId: claims.companyId,
      expiresAt: expires,
    );
  }

  Result<AuthSession> _sessionFrom(Object? data) {
    if (data is! Map) {
      return const Err(ApiException(code: 'auth_bad_response', message: 'auth_bad_response'));
    }
    final map = Map<String, dynamic>.from(data);
    final access = map['access_token'] as String?;
    if (access == null) {
      return Err(ApiException.fromBody(map, 200));
    }
    final claims = JwtClaims.parse(access);
    final refresh = (map['refresh_token'] as String?) ?? '';
    final session = AuthSession(
      accessToken: access,
      refreshToken: refresh,
      profileId: claims?.subject ?? (map['user'] is Map ? '${(map['user'] as Map)['id']}' : ''),
      role: UserRole.fromApi(claims?.apiRole),
      email: claims?.email,
      companyId: claims?.companyId,
      expiresAt: claims?.expiresAt,
    );
    return Success(session);
  }
}
