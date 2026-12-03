import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/location/location_source.dart';

enum LocationSharingStatus { off, asking, running, denied, deniedForever, serviceDisabled }

class LocationSharingState {
  const LocationSharingState({required this.status, this.lastSentAt, this.sentCount = 0});

  const LocationSharingState.off() : this(status: LocationSharingStatus.off);

  final LocationSharingStatus status;
  final DateTime? lastSentAt;
  final int sentCount;

  bool get isRunning => status == LocationSharingStatus.running;
}

/// مشاركة موقع السائق أثناء الرحلة النشطة: كل 20 ثانية طالما التطبيق في المقدمة.
/// الخلفية الكاملة (خدمة أندرويد) خطوة لاحقة في التو دو.
class LocationSharingCubit extends Cubit<LocationSharingState> {
  LocationSharingCubit({required ApiClient api, required LocationSource source})
      : _api = api,
        _source = source,
        super(const LocationSharingState.off());

  static const Duration interval = Duration(seconds: 20);

  final ApiClient _api;
  final LocationSource _source;
  Timer? _timer;
  String? _tripId;
  int _sent = 0;

  Future<void> start(String tripId) async {
    if (state.isRunning && _tripId == tripId) return;
    emit(const LocationSharingState(status: LocationSharingStatus.asking));
    final perm = await _source.ensurePermission();
    if (perm != LocationPermissionState.granted) {
      emit(LocationSharingState(status: switch (perm) {
        LocationPermissionState.denied => LocationSharingStatus.denied,
        LocationPermissionState.deniedForever => LocationSharingStatus.deniedForever,
        LocationPermissionState.serviceDisabled => LocationSharingStatus.serviceDisabled,
        _ => LocationSharingStatus.denied,
      }));
      return;
    }
    _tripId = tripId;
    _timer?.cancel();
    emit(LocationSharingState(status: LocationSharingStatus.running, sentCount: _sent));
    await _tick();
    _timer = Timer.periodic(interval, (_) => _tick());
  }

  Future<void> _tick() async {
    final tripId = _tripId;
    if (tripId == null || isClosed) return;
    final fix = await _source.current();
    if (fix == null || isClosed || _tripId == null) return;
    final result = await _api.postJson(Endpoints.tripPositions(tripId), body: fix.toJson());
    if (isClosed || _tripId == null) return;
    if (result.isSuccess) {
      _sent += 1;
      emit(LocationSharingState(
        status: LocationSharingStatus.running,
        lastSentAt: DateTime.now(),
        sentCount: _sent,
      ));
    }
  }

  Future<void> openSettings() => _source.openSettings();

  void stop() {
    _timer?.cancel();
    _timer = null;
    _tripId = null;
    if (!isClosed) emit(const LocationSharingState.off());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
