import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/sse_client.dart';
import '../data/tracking_repository.dart';
import '../model/trip_tracking.dart';

class TrackingState extends Equatable {
  const TrackingState({
    this.loading = true,
    this.tracking,
    this.positions = const <TripPosition>[],
    this.route,
    this.error,
    this.updatedAt,
  });

  final bool loading;
  final TripTracking? tracking;
  final List<TripPosition> positions;
  final TripRoute? route;
  final ApiException? error;
  final DateTime? updatedAt;

  TripPosition? get lastPosition =>
      tracking?.lastPosition ?? (positions.isEmpty ? null : positions.first);

  TrackingState copyWith({
    bool? loading,
    TripTracking? tracking,
    List<TripPosition>? positions,
    TripRoute? route,
    ApiException? error,
    bool clearError = false,
    DateTime? updatedAt,
  }) =>
      TrackingState(
        loading: loading ?? this.loading,
        tracking: tracking ?? this.tracking,
        positions: positions ?? this.positions,
        route: route ?? this.route,
        error: clearError ? null : (error ?? this.error),
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => <Object?>[loading, tracking, positions, route, error, updatedAt];
}

/// يستطلع موقع الرحلة كل [pollInterval] ما دامت الشاشة مفتوحة فقط.
class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit(
    this._repository,
    this._tripId, {
    this.pollInterval = const Duration(seconds: 15),
    SseClient? sse,
    Future<String?> Function()? tokenProvider,
    DateTime Function()? clock,
  })  : _sse = sse,
        _tokenProvider = tokenProvider,
        _clock = clock ?? DateTime.now,
        super(const TrackingState());

  final DateTime Function() _clock;

  final TrackingRepository _repository;
  final String _tripId;
  final Duration pollInterval;
  final SseClient? _sse;
  final Future<String?> Function()? _tokenProvider;
  Timer? _timer;
  StreamSubscription<SseEvent>? _sub;

  Future<void> start() async {
    await refresh();
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => refresh(silent: true));
  }

  /// الوضع الحي: بث SSE من الـAPI، ومع أي خطأ نرجع للاستطلاع العادي.
  Future<void> startLive() async {
    await refresh();
    final sse = _sse;
    final tokenProvider = _tokenProvider;
    if (sse == null || tokenProvider == null) {
      return _startPollingFallback();
    }
    final token = await tokenProvider();
    _sub = sse.open('/v1/trips/$_tripId/stream', token: token).listen(
      _onEvent,
      onError: (_) => _startPollingFallback(),
      onDone: () {},
      cancelOnError: false,
    );
  }

  void _onEvent(SseEvent ev) {
    if (isClosed) return;
    if (ev.event == 'position') {
      final pos = TripPosition.fromJson(ev.data);
      emit(state.copyWith(
        positions: <TripPosition>[pos, ...state.positions],
        updatedAt: _clock(),
      ));
    } else if (ev.event == 'status') {
      final current = state.tracking;
      if (current != null) {
        emit(state.copyWith(
          tracking: TripTracking(
            tripId: current.tripId,
            status: '${ev.data['status'] ?? current.status}',
            lastPosition: current.lastPosition,
            stops: current.stops,
            distanceToNextStopKm: current.distanceToNextStopKm,
          ),
          updatedAt: _clock(),
        ));
      }
    } else if (ev.event == 'done') {
      unawaited(refresh(silent: true));
    }
  }

  void _startPollingFallback() {
    if (isClosed || _timer != null) return;
    _timer = Timer.periodic(pollInterval, (_) => refresh(silent: true));
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) emit(state.copyWith(loading: true, clearError: true));
    final trackingResult = await _repository.tracking(_tripId);
    final positionsResult = await _repository.positions(_tripId);
    final routeResult = await _repository.route(_tripId);
    if (isClosed) return;
    final error = trackingResult.errorOrNull ?? positionsResult.errorOrNull;
    emit(TrackingState(
      loading: false,
      tracking: trackingResult.valueOrNull ?? state.tracking,
      positions: positionsResult.valueOrNull ?? state.positions,
      route: routeResult.valueOrNull ?? state.route,
      error: error,
      updatedAt: error == null ? _clock() : state.updatedAt,
    ));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
