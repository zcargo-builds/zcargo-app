import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/endpoints.dart';
import '../result/result.dart';
import 'auth_repository.dart';
import 'token_store.dart';
import 'user_role.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class SessionLoading extends SessionState {
  const SessionLoading();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut({this.message});

  final String? message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// لا شبكة عند بدء التشغيل والجلسة محفوظة: نبقى مسجّلين ولا نطرد المستخدم.
final class SessionOffline extends SessionState {
  const SessionOffline();
}

/// حساب سائق/شريك في انتظار قرار الأدمن.
final class SessionPendingReview extends SessionState {
  const SessionPendingReview({this.email});

  final String? email;

  @override
  List<Object?> get props => <Object?>[email];
}

/// طلب شراكة مرفوض — الرفض حالة محفوظة بسبب، وليست حذفاً.
final class SessionRejected extends SessionState {
  const SessionRejected({this.email, this.reason});

  final String? email;
  final String? reason;

  @override
  List<Object?> get props => <Object?>[email, reason];
}

/// نتيجة إنشاء حساب.
enum SignUpOutcome { active, pendingReview, confirmEmail, rateLimited, error }

final class SessionActive extends SessionState {
  const SessionActive({
    required this.profileId,
    required this.role,
    this.email,
    this.companyId,
    this.companyName,
    this.permissions = const <String>{},
  });

  final String profileId;
  final UserRole role;
  final String? email;
  final String? companyId;
  final String? companyName;
  final Set<String> permissions;

  UserRole get effectiveRole => role.upgradeWith(permissions);

  SessionActive copyWith({Set<String>? permissions}) => SessionActive(
        profileId: profileId,
        role: role,
        email: email,
        companyId: companyId,
        companyName: companyName,
        permissions: permissions ?? this.permissions,
      );

  @override
  List<Object?> get props =>
      <Object?>[profileId, role, email, companyId, companyName, permissions];
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required AuthRepository auth,
    required TokenStore tokens,
    ApiClient? api,
  })  : _auth = auth,
        _tokens = tokens,
        _api = api,
        super(const SessionLoading());

  final AuthRepository _auth;
  final TokenStore _tokens;
  final ApiClient? _api;

  /// اسم الشركة من /v1/company — يُعرض بدل معرّف الشركة في الملف الشخصي.
  Future<String?> _companyName() async {
    final api = _api;
    if (api == null) return null;
    final result = await api.getJson(Endpoints.company);
    return result.fold((json) {
      final company = json['company'];
      if (company is Map) {
        final name = company['name'];
        if (name is String && name.isNotEmpty) return name;
      }
      return null;
    }, (_) => null);
  }

  /// الدور والشركة من صف الحساب في الخادم.
  /// توكن المستخدم الجديد لا يحمل company_id، فقراءة الـJWT وحدها كانت تعرض
  /// «الحساب مش مربوط بشركة» لعميل يملك شركة شخصية فعلاً.
  Future<({UserRole? role, String? companyId})> _identity() async {
    final st = await registrationState();
    if (st == null) return (role: null, companyId: null);
    final rawRole = st['role'];
    final companyId = st['companyId'];
    return (
      role: rawRole is String ? UserRole.fromApi(rawRole) : null,
      companyId: companyId is String ? companyId : null,
    );
  }

  /// صلاحيات المستخدم من /v1/me/permissions — بها تُرقّى الشاشات (منسّق/مدير شركة).
  /// بدونها كل مستخدم شركة يفضل على شاشات العميل العادية.
  Future<Set<String>> _permissions() async {
    final api = _api;
    if (api == null) return const <String>{};
    final result = await api.getJson(Endpoints.mePermissions);
    return result.fold((json) {
      final list = json['permissions'];
      if (list is! List) return const <String>{};
      return list.map((e) => '$e').toSet();
    }, (_) => const <String>{});
  }

  /// حالة التسجيل من الخادم: هل للحساب ملف؟ وهل هو مفعّل أم في الانتظار؟
  Future<Map<String, dynamic>?> registrationState() async {
    final api = _api;
    if (api == null) return null;
    final result = await api.getJson(Endpoints.meRegistration);
    return result.fold((json) => json, (_) => null);
  }

  Future<ApiException?> _register(Map<String, dynamic> body) async {
    final api = _api;
    if (api == null) {
      return const ApiException(code: 'api_missing', message: 'api_missing');
    }
    final result = await api.postJson(Endpoints.authRegister, body: body);
    return result.errorOrNull;
  }

  /// يقرأ حالة التسجيل ويصدر الحالة المناسبة. ترجع true لو الحساب مفعّل.
  Future<bool> _applyRegistration(String? email) async {
    final reg = await registrationState();
    if (reg == null) return true; // تعذر الاتصال: لا نحجب الدخول بسبب قراءة فاشلة
    if (reg['registered'] != true) {
      await _register(<String, dynamic>{'kind': 'client'});
    }
    final status = await registrationState();
    final accountStatus = status?['accountStatus'];
    if (accountStatus == 'pending_review') {
      emit(SessionPendingReview(email: email));
      return false;
    }
    if (accountStatus == 'rejected') {
      final app = status?['application'];
      final reason = app is Map ? app['rejectReason'] as String? : null;
      emit(SessionRejected(email: email, reason: reason));
      return false;
    }
    return true;
  }

  Future<void> bootstrap() async {
    final AuthSession? restored;
    try {
      restored = await _auth.restore();
    } on AuthOfflineException {
      // الشبكة غائبة: الجلسة المحفوظة لم تُرفض، فلا نعرض شاشة الدخول.
      if (!isClosed) emit(const SessionOffline());
      return;
    }
    if (restored == null) {
      if (!isClosed) emit(const SessionSignedOut());
      return;
    }
    final permissions = await _permissions();
    final identity = await _identity();
    final companyId = identity.companyId ?? restored.companyId;
    emit(SessionActive(
      profileId: restored.profileId,
      role: identity.role ?? restored.role,
      email: restored.email,
      companyId: companyId,
      companyName: companyId == null ? null : await _companyName(),
      permissions: permissions,
    ));
  }

  Future<ApiException?> signIn({required String email, required String password}) async {
    final result = await _auth.signIn(email: email, password: password);
    final error = result.errorOrNull;
    if (error != null) return error;
    final session = result.valueOrNull;
    if (session == null) return null;
    // التوكينات تُحفظ قبل أي طلب API، وإلا صار كل طلب unauthorized.
    await _tokens.save(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    if (isClosed) return null;
    if (!await _applyRegistration(session.email)) return null;
    if (isClosed) return null;
    final permissions = await _permissions();
    final identity = await _identity();
    final companyId = identity.companyId ?? session.companyId;
    emit(SessionActive(
      profileId: session.profileId,
      role: identity.role ?? session.role,
      email: session.email,
      companyId: companyId,
      companyName: companyId == null ? null : await _companyName(),
      permissions: permissions,
    ));
    return null;
  }

  ApiException? lastSignUpError;

  /// تسجيل عميل: حساب بريد يتفعّل فوراً على شركة شخصية، بلا موافقة.
  Future<SignUpOutcome> signUpClient({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final res = await _auth.signUp(email: email, password: password);
    lastSignUpError = res.errorOrNull;
    if (res.errorOrNull != null) {
      return res.errorOrNull!.isRateLimited ? SignUpOutcome.rateLimited : SignUpOutcome.error;
    }
    final session = res.valueOrNull;
    if (session == null) return SignUpOutcome.confirmEmail;
    await _tokens.save(accessToken: session.accessToken, refreshToken: session.refreshToken);
    final err = await _register(<String, dynamic>{
      'kind': 'client',
      'fullName': fullName,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    });
    if (err != null) {
      lastSignUpError = err;
      return SignUpOutcome.error;
    }
    final st = await registrationState();
    final companyId = st?['companyId'] as String?;
    final permissions = await _permissions();
    emit(SessionActive(
      profileId: session.profileId,
      role: session.role,
      email: session.email,
      companyId: companyId,
      companyName: companyId == null ? null : await _companyName(),
      permissions: permissions,
    ));
    return SignUpOutcome.active;
  }

  /// تسجيل شريك (سواق): الحساب يدخل الانتظار حتى يوافق عليه الأدمن.
  Future<SignUpOutcome> signUpPartner({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String? vehicleType,
    String? plateNo,
    String? licenseNo,
  }) async {
    final res = await _auth.signUp(email: email, password: password);
    lastSignUpError = res.errorOrNull;
    if (res.errorOrNull != null) {
      return res.errorOrNull!.isRateLimited ? SignUpOutcome.rateLimited : SignUpOutcome.error;
    }
    final session = res.valueOrNull;
    if (session == null) return SignUpOutcome.confirmEmail;
    await _tokens.save(accessToken: session.accessToken, refreshToken: session.refreshToken);
    final err = await _register(<String, dynamic>{
      'kind': 'partner',
      'fullName': fullName,
      'phone': phone,
      if (vehicleType != null) 'vehicleType': vehicleType,
      if (plateNo != null) 'plateNo': plateNo,
      if (licenseNo != null) 'licenseNo': licenseNo,
    });
    if (err != null) {
      lastSignUpError = err;
      return SignUpOutcome.error;
    }
    emit(SessionPendingReview(email: email));
    return SignUpOutcome.pendingReview;
  }

  /// يعيد تقديم طلب شريك مرفوض (الرفض يبقى محفوظاً، والطلب الجديد يدخل الانتظار).
  Future<ApiException?> reapplyAsPartner({
    required String fullName,
    required String phone,
    String? vehicleType,
    String? plateNo,
    String? licenseNo,
  }) async {
    final err = await _register(<String, dynamic>{
      'kind': 'partner',
      'fullName': fullName,
      'phone': phone,
      if (vehicleType != null) 'vehicleType': vehicleType,
      if (plateNo != null) 'plateNo': plateNo,
      if (licenseNo != null) 'licenseNo': licenseNo,
    });
    if (err != null) return err;
    emit(SessionPendingReview());
    return null;
  }

  /// يحدّث حالة الحساب (شاشة الانتظار تسأل: هل وافق الأدمن؟).
  Future<void> recheckRegistration() async {
    await _applyRegistration(null);
  }

  Future<bool> refresh() async {
    final ok = await _auth.refreshSession();
    if (!ok) emit(const SessionSignedOut());
    return ok;
  }

  Future<void> signOut() async {
    // امسح الكاش أولًا عشان أي restore متزامن ما يرجعش الجلسة،
    // وبعدين امسح التخزين الآمن — لو فشل التخزين ما نعلّقش واجهة الخروج.
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await _tokens.clear();
    } catch (_) {}
    if (!isClosed) emit(const SessionSignedOut());
  }

  /// حذف الحساب: بيانات التطبيق على الـAPI ثم مستخدم Supabase ثم الجلسة المحلية.
  /// 404/405 من الـAPI يعني المسار غير منشور بعد — نكمل بحذف Auth.
  Future<Result<void>> deleteAccount({
    required Future<Result<void>> Function() deleteAppData,
  }) async {
    final app = await deleteAppData();
    final appErr = app.errorOrNull;
    final missingOnServer = appErr != null &&
        (appErr.statusCode == 404 ||
            appErr.statusCode == 405 ||
            appErr.code == 'not_found');
    if (appErr != null && !missingOnServer) return Err(appErr);

    final auth = await _auth.deleteAuthUser();
    if (auth.errorOrNull != null) return Err(auth.errorOrNull!);

    await signOut();
    return const Success(null);
  }

  void applyPermissions(Set<String> permissions) {
    final current = state;
    if (current is SessionActive) emit(current.copyWith(permissions: permissions));
  }
}
