import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/endpoints.dart';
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

  Future<void> bootstrap() async {
    final restored = await _auth.restore();
    if (restored == null) {
      emit(const SessionSignedOut());
      return;
    }
    final permissions = await _permissions();
    emit(SessionActive(
      profileId: restored.profileId,
      role: restored.role,
      email: restored.email,
      companyId: restored.companyId,
      companyName: restored.companyId == null ? null : await _companyName(),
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
    final permissions = await _permissions();
    emit(SessionActive(
      profileId: session.profileId,
      role: session.role,
      email: session.email,
      companyId: session.companyId,
      companyName: session.companyId == null ? null : await _companyName(),
      permissions: permissions,
    ));
    return null;
  }

  Future<bool> refresh() async {
    final ok = await _auth.refreshSession();
    if (!ok) emit(const SessionSignedOut());
    return ok;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _tokens.clear();
    emit(const SessionSignedOut());
  }

  void applyPermissions(Set<String> permissions) {
    final current = state;
    if (current is SessionActive) emit(current.copyWith(permissions: permissions));
  }
}
