import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/trips/model/trip_tracking.dart';

void main() {
  test('parses the OSRM-backed route payload', () {
    final r = TripRoute.fromJson({
      'planned': {
        'coordinates': [
          {'lat': 31.2, 'lng': 29.9},
          {'lat': 31.33, 'lng': 30.05},
        ],
        'distanceKm': 245.3,
        'durationMin': 190,
      },
      'remaining': {
        'coordinates': [
          {'lat': 31.21, 'lng': 29.95},
          {'lat': 31.33, 'lng': 30.05},
        ],
        'distanceKm': 120.0,
        'durationMin': 95,
      },
      'trail': [
        {'lat': 31.21, 'lng': 29.95, 'recorded_at': '2026-12-03T21:00:00Z'},
      ],
      'lastPosition': {'lat': 31.21, 'lng': 29.95, 'recordedAt': '2026-12-03T21:00:00Z'},
    });
    expect(r.planned?.points, hasLength(2));
    expect(r.planned?.distanceKm, 245.3);
    expect(r.remaining?.durationMin, 95);
    expect(r.trail.single.lat, 31.21);
    expect(r.lastPosition?.recordedAt, isNotNull);
  });

  test('tolerates null legs when OSRM is down', () {
    final r = TripRoute.fromJson({'planned': null, 'remaining': null, 'trail': const []});
    expect(r.planned, isNull);
    expect(r.remaining, isNull);
    expect(r.trail, isEmpty);
  });
}
