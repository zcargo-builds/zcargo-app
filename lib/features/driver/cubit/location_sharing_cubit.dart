import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/location/location_source.dart';
import '../../../core/offline/offline_queue.dart';

enum LocationSharingStatus { off, asking, running, denied, deniedForever, serviceDisabled }

class LocationSharingState {
  const LocationSharingState({required this.status, this.lastSentAt, this.sentCount = 0});

  const LocationSharingState.off() : this(status: LocationSharingStatus.off);

  final LocationSharingStatus status;
  final DateTime? lastSentAt;
  final int sentCount;

  bool get isRunning => status == LocationSharingStatus.running;
}

/// مشاركة موقع السائق أثناء الرحلة النشطة.
/// [start] مؤقت داخلي كل 20 ثانية، و[startInBackground] تدفق من النظام —
/// الاتنين بيشتغلوا والتطبيق مفتوح في المقدمة. الإصدار ده مافيهوش تصريح خلفية
/// ولا خدمة أمامية، فلما النظام يوقف التطبيق المشاركة بتقف لوحدها من غير ما
/// يحصل كراش أو لوب على إذن الموقع.
class LocationSharingCubit extends Cubit<LocationSharingState> {
  LocationSharingCubit({required ApiClient api, required LocationSource source, OfflineQueue? queue})
      : _api = api,
        _source = source,
        _queue = queue,
        super(const LocationSharingState.off());

  static const Duration interval = Duration(seconds: 20);

  final ApiClient _api;
  final LocationSource _source;

  /// مواقع اتقرأت والشبكة مقطوعة — بتتبعت أول ما الشبكة ترجع.
  final OfflineQueue? _queue;
  int _queued = 0;

  /// عدد المواقع المتسجلة على الجهاز (للعرض في الشاشة).
  int get queuedPositions => _queued;
  Timer? _timer;
  StreamSubscription<LocationFix>? _sub;
  String? _tripId;
  int _sent = 0;

  /// مشاركة في المقدمة: تTick كل 20 ثانية.
  Future<void> start(String tripId) => _begin(tripId, background: false);

  /// مشاركة مستمرة: تدفق من النظام، وعلى أندرويد بيكمل والتطبيق مقفول.
  Future<void> startInBackground(String tripId) => _begin(tripId, background: true);

  Future<void> _begin(String tripId, {required bool background}) async {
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
    await _sub?.cancel();
    _sub = null;
    emit(LocationSharingState(status: LocationSharingStatus.running, sentCount: _sent));
    await _flushQueued(tripId);
    await _tick();
    if (background) {
      _sub = _source.positions().listen((fix) async {
        if (isClosed || _tripId == null) return;
        await _send(tripId, fix);
      });
    } else {
      _timer = Timer.periodic(interval, (_) => _tick());
    }
  }

  Future<void> _tick() async {
    final tripId = _tripId;
    if (tripId == null || isClosed) return;
    final fix = await _source.current();
    if (fix == null || isClosed || _tripId == null) return;
    await _send(tripId, fix);
  }

  /// يبعت المواقع اللي اتسجلت والشبكة مقطوعة، ويسيب اللي لسه فاشل في الطابور.
  Future<void> _flushQueued(String tripId) async {
    final queue = _queue;
    if (queue == null) return;
    try {
      final report = await queue.flush((action) async {
        final r = await _api.postJson(action.path, body: action.body, idempotencyKey: action.idempotencyKey);
        if (r.isSuccess) return FlushOutcome.sent;
        final error = r.errorOrNull;
        if (error == null) return FlushOutcome.sent;
        return error.code == 'network_unavailable' ? FlushOutcome.retryLater : FlushOutcome.duplicate;
      });
      _queued = report.remaining;
    } catch (_) {
      // التخزين غير متاح — نكمل بالمؤقت العادي.
    }
  }

  Future<void> _send(String tripId, LocationFix fix) async {
    final result = await _api.postJson(Endpoints.tripPositions(tripId), body: fix.toJson());
    if (result.errorOrNull?.code == 'network_unavailable') {
      await _recordLocally(tripId, fix);
      return;
    }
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

  Future<void> _recordLocally(String tripId, LocationFix fix) async {
    final queue = _queue;
    if (queue == null) return;
    try {
      await queue.add(
        method: 'POST',
        path: Endpoints.tripPositions(tripId),
        body: fix.toJson(),
        idempotencyKey: 'pos-$tripId-${fix.recordedAt.toUtc().millisecondsSinceEpoch}',
      );
      _queued += 1;
      if (!isClosed) {
        emit(LocationSharingState(
          status: LocationSharingStatus.running,
          lastSentAt: state.lastSentAt,
          sentCount: _sent,
        ));
      }
    } catch (_) {
      // بدون تخزين محلي: القراءة دي تضيع بدل ما نرمي استثناء في تدفق الموقع.
    }
  }

  Future<void> openSettings() => _source.openSettings();

  void stop() {
    _timer?.cancel();
    _timer = null;
    _sub?.cancel();
    _sub = null;
    _tripId = null;
    if (!isClosed) emit(const LocationSharingState.off());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
