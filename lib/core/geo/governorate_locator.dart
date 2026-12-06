import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

import 'egypt_locations.dart';

/// يحدّد المحافظة من نقطة على الخريطة بحدود المحافظات الحقيقية
/// (geoBoundaries / OpenStreetMap، مبسّطة) المحفوظة داخل التطبيق.
class GovernorateLocator {
  GovernorateLocator._(this._shapes);

  final List<_Shape> _shapes;

  static GovernorateLocator? _instance;

  /// للاختبارات: يحمّل من نص JSON جاهز.
  static GovernorateLocator fromJson(String raw) {
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return GovernorateLocator._([
      for (final m in list)
        _Shape(
          m['n'] as String,
          [
            for (final ring in (m['p'] as List))
              [for (final pt in (ring as List)) (lng: (pt[0] as num).toDouble(), lat: (pt[1] as num).toDouble())],
          ],
        ),
    ]);
  }

  static Future<GovernorateLocator> load() async {
    final cached = _instance;
    if (cached != null) return cached;
    return _instance = fromJson(await rootBundle.loadString('assets/geo/egypt_adm1.json'));
  }

  /// اسم المحافظة اللي فيها النقطة، أو null لو النقطة برّا مصر.
  String? governorateAt(LatLng p) {
    for (final s in _shapes) {
      for (final ring in s.rings) {
        if (_inside(ring, p.longitude, p.latitude)) return s.name;
      }
    }
    return null;
  }

  /// أقرب منطقة معروفة داخل المحافظة (بالمركز التقريبي).
  static EgyptArea? nearestArea(String governorate, LatLng p) {
    final g = governorateByName(governorate);
    if (g == null || g.areas.isEmpty) return null;
    const d = Distance();
    EgyptArea? best;
    double bestD = double.infinity;
    for (final a in g.areas) {
      final m = d(p, LatLng(a.lat, a.lng));
      if (m < bestD) {
        bestD = m;
        best = a;
      }
    }
    return best;
  }

  static bool _inside(List<({double lng, double lat})> ring, double x, double y) {
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final a = ring[i];
      final b = ring[j];
      if ((a.lat > y) != (b.lat > y) && x < (b.lng - a.lng) * (y - a.lat) / (b.lat - a.lat) + a.lng) {
        inside = !inside;
      }
    }
    return inside;
  }
}

class _Shape {
  _Shape(this.name, this.rings);
  final String name;
  final List<List<({double lng, double lat})>> rings;
}
