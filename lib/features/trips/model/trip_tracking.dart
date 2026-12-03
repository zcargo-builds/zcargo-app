/// GET /v1/trips/:id/tracking — آخر موقع + المحطات + المسافة للمحطة القادمة.
class TripPosition {
  const TripPosition({
    required this.lat,
    required this.lng,
    this.speedMps,
    this.recordedAt,
  });

  final double lat;
  final double lng;
  final double? speedMps;
  final DateTime? recordedAt;

  factory TripPosition.fromJson(Map<String, dynamic> json) => TripPosition(
        lat: _toDouble(json['lat']) ?? 0,
        lng: _toDouble(json['lng'] ?? json['lon']) ?? 0,
        speedMps: _toDouble(json['speed_mps'] ?? json['speedMps']),
        recordedAt: DateTime.tryParse('${json['recorded_at'] ?? json['recordedAt'] ?? ''}')?.toLocal(),
      );
}

class TripStop {
  const TripStop({
    required this.seq,
    required this.kind,
    this.address,
    this.arrivedAt,
  });

  final int seq;
  final String kind;
  final String? address;
  final DateTime? arrivedAt;

  factory TripStop.fromJson(Map<String, dynamic> json) => TripStop(
        seq: (json['seq'] is num) ? (json['seq'] as num).toInt() : 0,
        kind: '${json['kind'] ?? 'stop'}',
        address: json['address'] as String?,
        arrivedAt: DateTime.tryParse('${json['arrived_at'] ?? ''}')?.toLocal(),
      );
}

class TripTracking {
  const TripTracking({
    required this.tripId,
    required this.status,
    this.lastPosition,
    this.stops = const <TripStop>[],
    this.distanceToNextStopKm,
  });

  final String tripId;
  final String status;
  final TripPosition? lastPosition;
  final List<TripStop> stops;
  final double? distanceToNextStopKm;

  factory TripTracking.fromJson(Map<String, dynamic> json) {
    final last = json['lastPosition'] ?? json['last_position'];
    final stops = json['stops'];
    return TripTracking(
      tripId: '${json['tripId'] ?? json['trip_id'] ?? ''}',
      status: '${json['status'] ?? 'unknown'}',
      lastPosition: last is Map
          ? TripPosition.fromJson(Map<String, dynamic>.from(last))
          : null,
      stops: stops is List
          ? stops
              .whereType<Map>()
              .map((e) => TripStop.fromJson(Map<String, dynamic>.from(e)))
              .toList(growable: false)
          : const <TripStop>[],
      distanceToNextStopKm: _toDouble(json['distanceToNextStopKm'] ?? json['distance_to_next_stop_km']),
    );
  }
}

double? _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

/// ساق مسار مرسومة على الطريق (من OSRM عبر GET /v1/trips/:id/route).
class RouteLeg {
  const RouteLeg({required this.points, required this.distanceKm, required this.durationMin});

  final List<TripPosition> points;
  final double distanceKm;
  final double durationMin;

  factory RouteLeg.fromJson(Map<String, dynamic> json) {
    final raw = json['coordinates'];
    final list = raw is List ? raw : const <dynamic>[];
    return RouteLeg(
      points: list
          .whereType<Map>()
          .map((e) => TripPosition.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.lat != 0 && p.lng != 0)
          .toList(growable: false),
      distanceKm: _toDouble(json['distanceKm'] ?? json['distance_km']) ?? 0,
      durationMin: _toDouble(json['durationMin'] ?? json['duration_min']) ?? 0,
    );
  }
}

/// مسار الرحلة على شبكة الطرق: المخطط (استلام→تسليم)، المتبقي من آخر موقع،
/// والمسار الفعلي المقطوع من النقاط المسجلة.
class TripRoute {
  const TripRoute({this.planned, this.remaining, this.trail = const <TripPosition>[], this.lastPosition});

  final RouteLeg? planned;
  final RouteLeg? remaining;
  final List<TripPosition> trail;
  final TripPosition? lastPosition;

  factory TripRoute.fromJson(Map<String, dynamic> json) {
    RouteLeg? leg(dynamic v) =>
        v is Map ? RouteLeg.fromJson(Map<String, dynamic>.from(v)) : null;
    final rawTrail = json['trail'];
    final trailList = rawTrail is List ? rawTrail : const <dynamic>[];
    final last = json['lastPosition'];
    return TripRoute(
      planned: leg(json['planned']),
      remaining: leg(json['remaining']),
      trail: trailList
          .whereType<Map>()
          .map((e) => TripPosition.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      lastPosition: last is Map ? TripPosition.fromJson(Map<String, dynamic>.from(last)) : null,
    );
  }
}
