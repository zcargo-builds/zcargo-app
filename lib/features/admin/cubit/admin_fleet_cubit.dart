import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/document.dart';
import '../model/fleet.dart';

class AdminFleetState extends Equatable {
  const AdminFleetState({
    this.loading = false,
    this.trucks = const <FleetTruck>[],
    this.drivers = const <DriverRow>[],
    this.types = const <TruckType>[],
    this.documents = const <AdminDocument>[],
    this.error,
  });

  final bool loading;
  final List<FleetTruck> trucks;
  final List<DriverRow> drivers;
  final List<TruckType> types;
  final List<AdminDocument> documents;
  final ApiException? error;

  /// المستندات اللي مستنية قرار مشغّل.
  List<AdminDocument> get awaitingReview =>
      documents.where((d) => d.awaitingReview).toList(growable: false);

  int get activeDrivers => drivers.where((d) => d.isActive).length;

  double get fleetRevenue => trucks.fold<double>(0, (sum, t) => sum + t.revenue);

  double? get averageUtilisation {
    final values = trucks.map((t) => t.utilisationPct).whereType<double>().toList();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  @override
  List<Object?> get props => <Object?>[loading, trucks, drivers, types, documents, error];
}

class AdminFleetCubit extends Cubit<AdminFleetState> {
  AdminFleetCubit(this._repository) : super(const AdminFleetState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(const AdminFleetState(loading: true));
    final types = await _repository.truckTypes();
    final trucks = await _repository.fleet();
    final drivers = await _repository.drivers();
    final documents = await _repository.documents();
    if (isClosed) return;
    emit(AdminFleetState(
      types: types.valueOrNull ?? const <TruckType>[],
      trucks: trucks.valueOrNull ?? const <FleetTruck>[],
      drivers: drivers.valueOrNull ?? const <DriverRow>[],
      documents: documents.valueOrNull ?? const <AdminDocument>[],
      error: types.errorOrNull ?? trucks.errorOrNull ?? drivers.errorOrNull ?? documents.errorOrNull,
    ));
  }

  Future<void> refresh() => load();

  /// قبول أو رفض مستند. الرفض لازم سبب، والخادم يرفض قراراً بلا سبب.
  Future<ApiException?> reviewDocument(AdminDocument document, {required bool accept, String? note}) async {
    final result = await _repository.reviewDocument(document.id, accept: accept, note: note);
    if (result.isSuccess) await load();
    return result.errorOrNull;
  }

  Future<ApiException?> setDriverStatus(DriverRow driver, String status, String reason) async {
    final result = await _repository.setDriverStatus(
      driverId: driver.id,
      status: status,
      reason: reason,
    );
    if (result.isSuccess) await load();
    return result.errorOrNull;
  }
}
