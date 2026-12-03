import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/rbac.dart';

class AdminRbacState extends Equatable {
  const AdminRbacState({
    this.loading = false,
    this.profiles = const <RbacProfile>[],
    this.roles = const <RbacRole>[],
    this.grants = const <RbacGrant>[],
    this.selected,
    this.error,
  });

  final bool loading;
  final List<RbacProfile> profiles;
  final List<RbacRole> roles;

  /// أدوار الشخص المختار.
  final List<RbacGrant> grants;
  final RbacProfile? selected;
  final ApiException? error;

  List<RbacGrant> get activeGrants => grants.where((g) => g.isActive).toList(growable: false);

  String roleLabel(String code) =>
      roles.where((r) => r.code == code).map((r) => r.label).firstOrNull ?? code;

  AdminRbacState copyWith({
    bool? loading,
    List<RbacProfile>? profiles,
    List<RbacRole>? roles,
    List<RbacGrant>? grants,
    RbacProfile? selected,
    ApiException? error,
    bool clearSelected = false,
  }) =>
      AdminRbacState(
        loading: loading ?? this.loading,
        profiles: profiles ?? this.profiles,
        roles: roles ?? this.roles,
        grants: grants ?? this.grants,
        selected: clearSelected ? null : (selected ?? this.selected),
        error: error,
      );

  @override
  List<Object?> get props => <Object?>[loading, profiles, roles, grants, selected, error];
}

/// شاشة الصلاحيات: مين عنده أي دور، ومنح/سحب دور بسبب إداري.
class AdminRbacCubit extends Cubit<AdminRbacState> {
  AdminRbacCubit(this._repository) : super(const AdminRbacState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final profiles = await _repository.rbacProfiles();
    final roles = await _repository.rbacRoles();
    if (isClosed) return;
    emit(AdminRbacState(
      profiles: profiles.valueOrNull ?? const <RbacProfile>[],
      roles: roles.valueOrNull ?? const <RbacRole>[],
      error: profiles.errorOrNull ?? roles.errorOrNull,
    ));
  }

  /// يفتح ملف شخص ويجيب أدواره.
  Future<void> select(RbacProfile profile) async {
    emit(state.copyWith(loading: true, selected: profile, grants: const <RbacGrant>[]));
    final grants = await _repository.rbacGrants(profile.id);
    if (isClosed) return;
    emit(state.copyWith(loading: false, grants: grants.valueOrNull ?? const <RbacGrant>[], error: grants.errorOrNull));
  }

  Future<ApiException?> grant(String roleCode, String reason) async {
    final profile = state.selected;
    if (profile == null) return null;
    final result = await _repository.grantRole(
      profileId: profile.id,
      roleCode: roleCode,
      companyId: profile.companyId,
      reason: reason,
    );
    if (result.isSuccess) await select(profile);
    return result.errorOrNull;
  }

  Future<ApiException?> revoke(RbacGrant grant, String reason) async {
    final profile = state.selected;
    if (profile == null) return null;
    final result = await _repository.revokeRole(
      profileId: profile.id,
      roleCode: grant.roleCode,
      companyId: grant.companyId,
      reason: reason,
    );
    if (result.isSuccess) await select(profile);
    return result.errorOrNull;
  }
}
