import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/driver_repository.dart';
import '../model/driver_trip.dart';

enum TripFilter { all, active, done, exception }

enum TripSort { newest, fare, weight }

class DriverTripsState extends Equatable {
  const DriverTripsState({
    this.loading = true,
    this.trips = const <DriverTrip>[],
    this.error,
    this.busy = false,
    this.filter = TripFilter.all,
    this.sort = TripSort.newest,
    this.query = '',
    this.compact = false,
  });

  final bool loading;
  final List<DriverTrip> trips;
  final ApiException? error;
  final bool busy;
  final TripFilter filter;
  final TripSort sort;
  final String query;
  final bool compact;

  int get activeCount => trips.where((t) => t.isActive).length;
  int get doneCount => trips.where((t) => t.isDone).length;
  int get exceptionCount => trips.where((t) => t.isException).length;

  /// مبلغ التحصيل المتوقع على الرحلات الجارية والمسلَّمة التي عليها تحصيل.
  double get codPending => trips
      .where((t) => t.hasCod && !t.isException)
      .fold<double>(0, (sum, t) => sum + (t.codAmount ?? 0));

  /// القائمة بعد البحث والتصفية والترتيب.
  List<DriverTrip> get visible {
    final q = query.trim().toLowerCase();
    final list = trips.where((t) {
      final passes = switch (filter) {
        TripFilter.all => true,
        TripFilter.active => t.isActive,
        TripFilter.done => t.isDone,
        TripFilter.exception => t.isException,
      };
      if (!passes) return false;
      if (q.isEmpty) return true;
      return [t.orderReference, t.truckPlate, t.pickupAddress, t.dropoffAddress, t.cargo]
          .whereType<String>()
          .any((s) => s.toLowerCase().contains(q));
    }).toList();
    switch (sort) {
      case TripSort.newest:
        list.sort((a, b) => (b.startedAt ?? DateTime(0)).compareTo(a.startedAt ?? DateTime(0)));
      case TripSort.fare:
        list.sort((a, b) => (b.fareAmount ?? 0).compareTo(a.fareAmount ?? 0));
      case TripSort.weight:
        list.sort((a, b) => (b.weightKg ?? 0).compareTo(a.weightKg ?? 0));
    }
    return list;
  }

  DriverTrip? byId(String id) {
    for (final t in trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  DriverTripsState copyWith({
    bool? loading,
    List<DriverTrip>? trips,
    ApiException? error,
    bool clearError = false,
    bool? busy,
    TripFilter? filter,
    TripSort? sort,
    String? query,
    bool? compact,
  }) =>
      DriverTripsState(
        loading: loading ?? this.loading,
        trips: trips ?? this.trips,
        error: clearError ? null : (error ?? this.error),
        busy: busy ?? this.busy,
        filter: filter ?? this.filter,
        sort: sort ?? this.sort,
        query: query ?? this.query,
        compact: compact ?? this.compact,
      );

  @override
  List<Object?> get props => <Object?>[loading, trips, error, busy, filter, sort, query, compact];
}

class DriverTripsCubit extends Cubit<DriverTripsState> {
  DriverTripsCubit(this._repository) : super(const DriverTripsState());

  final DriverRepository _repository;

  void setFilter(TripFilter filter) => emit(state.copyWith(filter: filter));
  void setSort(TripSort sort) => emit(state.copyWith(sort: sort));
  void setQuery(String query) => emit(state.copyWith(query: query));
  void toggleDensity() => emit(state.copyWith(compact: !state.compact));

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    await _fetch();
  }

  /// تحديث صامت: يبقي القائمة ظاهرة بدل شاشة التحميل.
  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    final result = await _repository.trips();
    if (isClosed) return;
    result.fold(
      (trips) => emit(state.copyWith(loading: false, trips: trips, clearError: true)),
      (error) => emit(state.copyWith(loading: false, error: error)),
    );
  }

  Future<List<TripAction>> actions(String tripId) async {
    final result = await _repository.actions(tripId);
    return result.valueOrNull ?? const <TripAction>[];
  }

  /// ينقل الرحلة إلى الحالة [to]. يرجع null عند النجاح أو الخطأ عند الفشل.
  Future<ApiException?> advance(String tripId, String to, {String? note}) async {
    emit(state.copyWith(busy: true, clearError: true));
    final repo = _repository;
    final result = (note != null && repo is NotedDriverRepository)
        ? await (repo as NotedDriverRepository).transitionTo(tripId, to, note: note)
        : await _repository.transition(tripId, to);
    if (isClosed) return null;
    final error = result.errorOrNull;
    emit(state.copyWith(busy: false));
    if (error != null) {
      emit(state.copyWith(error: error));
      return error;
    }
    await refresh();
    return null;
  }

  /// متوافق مع الاستدعاء القديم.
  Future<bool> transition(String tripId, String action) async => await advance(tripId, action) == null;
}
