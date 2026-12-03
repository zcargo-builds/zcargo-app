import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/tracking_repository.dart';
import '../model/trip_tracking.dart';

class TrackingState extends Equatable {
  const TrackingState({
    this.loading = true,
    this.tracking,
    this.positions = const <TripPosition>[],
    this.error,
    this.updatedAt,
  });

  final bool loading;
  final TripTracking? tracking;
  final List<TripPosition> positions;
  final ApiException? error;
  final DateTime? updatedAt;

  TripPosition? get lastPosition =>
      tracking?.lastPosition ?? (positions.isEmpty ? null : positions.first);

  TrackingState copyWith({
    bool? loading,
    TripTracking? tracking,
    List<TripPosition>? positions,
    ApiException? error,
    bool clearError = false,
    DateTime? updatedAt,
  }) =>
      TrackingState(
        loading: loading ?? this.loading,
        tracking: tracking ?? this.tracking,
        positions: positions ?? this.positions,
        error: clearError ? null : (error ?? this.error),
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => <Object?>[loading, tracking, positions, error, updatedAt];
}

/// يستطلع موقع الرحلة كل [pollInterval] ما دامت الشاشة مفتوحة فقط.
class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit(
    this._repository,
    this._tripId, {
    this.pollInterval = const Duration(seconds: 15),
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const TrackingState());

  final DateTime Function() _clock;

  final TrackingRepository _repository;
  final String _tripId;
  final Duration pollInterval;
  Timer? _timer;

  Future<void> start() async {
    await refresh();
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => refresh(silent: true));
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) emit(state.copyWith(loading: true, clearError: true));
    final trackingResult = await _repository.tracking(_tripId);
    final positionsResult = await _repository.positions(_tripId);
    if (isClosed) return;
    final error = trackingResult.errorOrNull ?? positionsResult.errorOrNull;
    emit(TrackingState(
      loading: false,
      tracking: trackingResult.valueOrNull ?? state.tracking,
      positions: positionsResult.valueOrNull ?? state.positions,
      error: error,
      updatedAt: error == null ? _clock() : state.updatedAt,
    ));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
