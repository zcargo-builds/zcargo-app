import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:zcargo_app/core/geo/governorate_locator.dart';

void main() {
  final locator = GovernorateLocator.fromJson(File('assets/geo/egypt_adm1.json').readAsStringSync());

  test('pins resolve to the right governorate', () {
    expect(locator.governorateAt(const LatLng(31.2001, 29.9187)), 'الإسكندرية');
    expect(locator.governorateAt(const LatLng(30.0444, 31.2357)), 'القاهرة');
    expect(locator.governorateAt(const LatLng(30.0131, 31.2089)), 'الجيزة');
    expect(locator.governorateAt(const LatLng(25.6872, 32.6396)), 'الأقصر');
    expect(locator.governorateAt(const LatLng(24.0889, 32.8998)), 'أسوان');
  });

  test('a pin outside Egypt has no governorate', () {
    expect(locator.governorateAt(const LatLng(35.0, 10.0)), isNull);
    expect(locator.governorateAt(const LatLng(40.7, -74.0)), isNull);
  });

  test('nearest area is picked inside the governorate', () {
    final a = GovernorateLocator.nearestArea('القاهرة', const LatLng(30.0444, 31.2357));
    expect(a, isNotNull);
  });
}
