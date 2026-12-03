import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/driver_repository.dart';
import '../model/driver_trip.dart';

class DriverTripsState extends Equatable {
  const DriverTripsState({
    this.loading = true,
    this.trips = const <DriverTrip>[],
    this.error,
    this.busy = false,
  });

  final bool loading;
  final List<DriverTrip> trips;
  final ApiException? error;
  final bool busy;

  DriverTripsState copyWith({
    bool? loading,
    List<DriverTrip>? trips,
    ApiException? error,
    bool clearError = false,
    bool? busy,
  }) =>
      DriverTripsState(
        loading: loading ?? this.loading,
        trips: trips ?? this.trips,
        error: clearError ? null : (error ?? this.error),
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => <Object?>[loading, trips, error, busy];
}

class DriverTripsCubit extends Cubit<DriverTripsState> {
  DriverTripsCubit(this._repository) : super(const DriverTripsState());

  final DriverRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await _repository.trips();
    if (isClosed) return;
    result.fold(
      (trips) => emit(state.copyWith(loading: false, trips: trips)),
      (error) => emit(state.copyWith(loading: false, error: error)),
    );
  }

  Future<List<TripAction>> actions(String tripId) async {
    final result = await _repository.actions(tripId);
    return result.valueOrNull ?? const <TripAction>[];
  }

  Future<bool> transition(String tripId, String action) async {
    emit(state.copyWith(busy: true, clearError: true));
    final result = await _repository.transition(tripId, action);
    if (isClosed) return false;
    final error = result.errorOrNull;
    if (error != null) {
      emit(state.copyWith(busy: false, error: error));
      return false;
    }
    await load();
    return true;
  }
}
