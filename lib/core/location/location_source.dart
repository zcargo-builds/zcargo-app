import 'dart:io';

import 'package:geolocator/geolocator.dart';

/// إحداثية واحدة جاهزة للإرسال للباكند (POST /v1/trips/:id/positions).
class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lng,
    this.speedMps,
    this.heading,
    this.accuracy,
    required this.recordedAt,
  });

  final double lat;
  final double lng;
  final double? speedMps;
  final double? heading;
  final double? accuracy;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        if (speedMps != null && speedMps! >= 0) 'speedMps': speedMps,
        if (heading != null && heading! >= 0 && heading! <= 360) 'heading': heading,
        if (accuracy != null && accuracy! >= 0) 'accuracy': accuracy,
        'recordedAt': recordedAt.toUtc().toIso8601String(),
      };
}

enum LocationPermissionState { granted, denied, deniedForever, serviceDisabled }

/// مصدر الموقع — غلاف رفيع حول geolocator حتى تبقى الكيوبيت قابلة للاختبار.
abstract class LocationSource {
  Future<LocationPermissionState> ensurePermission();
  Future<LocationFix?> current();

  /// تدفق مواقع مستمر. على أندرويد بيعتمد على خدمة أمامية (foreground service)
  /// فالمشاركة بتكمل والتطبيق في الخلفية، وعلى باقي المنصات بيقلل استهلاك البطارية
  /// عبر distanceFilter.
  Stream<LocationFix> positions();

  /// يفتح إعدادات التطبيق عند الرفض الدائم؛ لا يفعل شيئاً في الاختبارات.
  Future<void> openSettings();
}

class GeolocatorSource implements LocationSource {
  const GeolocatorSource();

  @override
  Future<LocationPermissionState> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationPermissionState.serviceDisabled;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return switch (perm) {
      LocationPermission.always || LocationPermission.whileInUse =>
        LocationPermissionState.granted,
      LocationPermission.deniedForever => LocationPermissionState.deniedForever,
      _ => LocationPermissionState.denied,
    };
  }

  @override
  Future<LocationFix?> current() async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      return LocationFix(
        lat: p.latitude,
        lng: p.longitude,
        speedMps: p.speed,
        heading: p.heading,
        accuracy: p.accuracy,
        recordedAt: p.timestamp,
      );
    } catch (_) {
      return null; // المحاولة التالية تعيد الإرسال
    }
  }

  @override
  Stream<LocationFix> positions() {
    const distanceFilter = 25;
    final stream = Platform.isAndroid
        ? Geolocator.getPositionStream(
            locationSettings: AndroidSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: distanceFilter,
              intervalDuration: const Duration(seconds: 20),
              foregroundNotificationConfig: const ForegroundNotificationConfig(
                notificationTitle: 'زد كارجو — مشاركة الموقع',
                notificationText: 'جاري إرسال موقع الشحنة للعميل',
                notificationChannelName: 'مشاركة الموقع',
                enableWakeLock: true,
                setOngoing: true,
              ),
            ),
          )
        : Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: distanceFilter,
            ),
          );
    return stream.map((p) => LocationFix(
          lat: p.latitude,
          lng: p.longitude,
          speedMps: p.speed,
          heading: p.heading,
          accuracy: p.accuracy,
          recordedAt: p.timestamp,
        ));
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
