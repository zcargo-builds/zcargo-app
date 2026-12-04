import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/partner_application.dart';

class AdminPartnersState extends Equatable {
  const AdminPartnersState({
    this.loading = false,
    this.busyId,
    this.applications = const <PartnerApplication>[],
    this.status = 'pending',
    this.error,
    this.done,
  });

  final bool loading;
  final String? busyId;
  final List<PartnerApplication> applications;
  final String status;
  final ApiException? error;

  /// آخر قرار نُفّذ فعلاً على الخادم (موافقة أو رفض) — الشاشة تعرضه بدل الافتراض.
  final String? done;

  @override
  List<Object?> get props => <Object?>[loading, busyId, applications, status, error, done];
}

class AdminPartnersCubit extends Cubit<AdminPartnersState> {
  AdminPartnersCubit(this._repo) : super(const AdminPartnersState());

  final AdminRepository _repo;

  AdminRepository get repository => _repo;

  Future<void> load({String? status}) async {
    final next = status ?? state.status;
    emit(AdminPartnersState(loading: true, status: next, applications: state.applications));
    final result = await _repo.partnerApplications(status: next);
    result.fold(
      (list) => emit(AdminPartnersState(status: next, applications: list)),
      (error) => emit(AdminPartnersState(status: next, error: error)),
    );
  }

  Future<void> approve(PartnerApplication app) async {
    emit(AdminPartnersState(loading: false, status: state.status, applications: state.applications, busyId: app.id));
    final result = await _repo.approvePartner(app.id);
    final error = result.errorOrNull;
    if (error != null) {
      emit(AdminPartnersState(status: state.status, applications: state.applications, error: error));
      return;
    }
    await load();
    emit(AdminPartnersState(status: state.status, applications: state.applications, done: 'تم تفعيل ${app.fullName ?? 'الشريك'}'));
  }

  Future<void> reject(PartnerApplication app, String reason) async {
    emit(AdminPartnersState(loading: false, status: state.status, applications: state.applications, busyId: app.id));
    final result = await _repo.rejectPartner(app.id, reason);
    final error = result.errorOrNull;
    if (error != null) {
      emit(AdminPartnersState(status: state.status, applications: state.applications, error: error));
      return;
    }
    await load();
    emit(AdminPartnersState(status: state.status, applications: state.applications, done: 'تم رفض ${app.fullName ?? 'الطلب'} بسبب: $reason'));
  }
}
