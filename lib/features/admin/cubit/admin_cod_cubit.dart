import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/admin_summary.dart';
import '../model/cod_collection.dart';

class AdminCodState extends Equatable {
  const AdminCodState({
    this.loading = false,
    this.collections = const <CodCollection>[],
    this.exposure = const CodExposure(),
    this.error,
    this.settlingId,
    this.statusFilter = 'all',
  });

  final bool loading;
  final List<CodCollection> collections;
  final CodExposure exposure;
  final ApiException? error;
  final String? settlingId;
  final String statusFilter;

  List<CodCollection> get visible => statusFilter == 'all'
      ? collections
      : collections.where((c) => c.status == statusFilter).toList(growable: false);

  double get totalShortfall =>
      collections.fold<double>(0, (sum, c) => sum + c.shortfall);

  int get shortCount => collections.where((c) => c.hasShortfall).length;

  double get settleableTotal => collections
      .where((c) => c.isSettleable)
      .fold<double>(0, (sum, c) => sum + (c.netPayable ?? 0));

  @override
  List<Object?> get props =>
      <Object?>[loading, collections, exposure, error, settlingId, statusFilter];
}

class AdminCodCubit extends Cubit<AdminCodState> {
  AdminCodCubit(this._repository) : super(const AdminCodState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(AdminCodState(loading: true, statusFilter: state.statusFilter));
    final overview = await _repository.overview();
    final list = await _repository.cod();
    if (isClosed) return;
    emit(AdminCodState(
      collections: list.valueOrNull ?? const <CodCollection>[],
      exposure: overview.valueOrNull?.cod ?? const CodExposure(),
      error: list.errorOrNull ?? overview.errorOrNull,
      statusFilter: state.statusFilter,
    ));
  }

  Future<void> refresh() => load();

  void setStatus(String status) => emit(state.copyWithFilter(status));

  Future<ApiException?> settle(CodCollection collection) async {
    emit(AdminCodState(
      collections: state.collections,
      exposure: state.exposure,
      statusFilter: state.statusFilter,
      settlingId: collection.id,
    ));
    final result = await _repository.settleCod(collection.id);
    if (isClosed) return result.errorOrNull;
    await load();
    return result.errorOrNull;
  }
}

extension on AdminCodState {
  AdminCodState copyWithFilter(String status) => AdminCodState(
        loading: loading,
        collections: collections,
        exposure: exposure,
        error: error,
        settlingId: settlingId,
        statusFilter: status,
      );
}
