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
