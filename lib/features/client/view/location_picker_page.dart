import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/geo/egypt_locations.dart';
import '../../../core/geo/governorate_locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';

/// اختيار موقع على الخريطة: العميل بيحرّك الخريطة والدبوس ثابت في النص،
/// أو بيضغط «موقعي الحالي». بيرجع [LatLng] أو null لو رجع من غير تأكيد.
class PickedLocation {
  const PickedLocation(this.point, this.governorate, this.area);
  final LatLng point;
  final String? governorate;
  final EgyptArea? area;
}

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, this.initial, this.showTiles = true, this.autoLocate = false, this.lockGovernorate, this.locator});

  /// لو محدد: الدبوس لازم يكون جوه المحافظة دي.
  final String? lockGovernorate;

  /// للاختبارات.
  final GovernorateLocator? locator;

  final LatLng? initial;
  final bool showTiles;

  /// يطلب الموقع الحالي أول ما الصفحة تفتح.
  final bool autoLocate;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  static const _egypt = LatLng(30.0444, 31.2357);
  final _map = MapController();
  late LatLng _center = widget.initial ?? _egypt;
  bool _locating = false;
  String? _note;
  GovernorateLocator? _locator;
  String? _gov;
  bool _outsideEgypt = false;

  @override
  void initState() {
    super.initState();
    _loadLocator();
    if (widget.autoLocate) WidgetsBinding.instance.addPostFrameCallback((_) => _useMyLocation());
  }

  Future<void> _loadLocator() async {
    try {
      _locator = widget.locator ?? await GovernorateLocator.load();
    } catch (_) {
      // لو حدود المحافظات مش متاحة، الخريطة تشتغل عادي من غير قفل.
      _locator = null;
    }
    if (mounted) _resolve();
  }

  void _resolve() {
    final l = _locator;
    if (l == null) {
      setState(() {
        _gov = null;
        _outsideEgypt = false;
      });
      return;
    }
    final g = l.governorateAt(_center);
    setState(() {
      _gov = g;
      _outsideEgypt = g == null;
    });
  }

  bool get _mismatch => widget.lockGovernorate != null && _gov != widget.lockGovernorate;

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _note = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _fail('شغّل خدمة الموقع (GPS) من إعدادات الموبايل.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _fail('محتاجين إذن الموقع. فعّله من إعدادات التطبيق أو حرّك الخريطة بإيدك.');
        return;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      final here = LatLng(p.latitude, p.longitude);
      if (!mounted) return;
      _map.move(here, 16);
      setState(() {
        _center = here;
        _locating = false;
      });
      _resolve();
    } catch (_) {
      _fail('مقدرناش نحدد موقعك. حرّك الخريطة واختار المكان بإيدك.');
    }
  }

  void _fail(String msg) {
    if (!mounted) return;
    setState(() {
      _locating = false;
      _note = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          const BrandHeader(title: 'حدد الموقع على الخريطة', showBack: true, height: 96),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: widget.initial == null ? 6.5 : 15,
                    backgroundColor: const Color(0xFFEDF1F6),
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                    onPositionChanged: (camera, hasGesture) {
                      _center = camera.center;
                      if (!hasGesture) return;
                      _resolve();
                    },
                  ),
                  children: [
                    if (widget.showTiles)
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.zcargo.zcargo_app',
                      ),
                  ],
                ),
                const IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 38),
                      child: Icon(Icons.location_on_rounded, size: 48, color: Tokens.brand),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: Tokens.s3,
                  top: Tokens.s3,
                  child: FloatingActionButton.small(
                    heroTag: 'my_location',
                    tooltip: 'موقعي الحالي',
                    onPressed: _locating ? null : _useMyLocation,
                    child: _locating
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location_rounded),
                  ),
                ),
                if (_locator != null)
                PositionedDirectional(
                  start: Tokens.s3,
                  top: Tokens.s3,
                  child: Material(
                    color: _mismatch || _outsideEgypt ? Tokens.danger : Tokens.surface,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s2),
                      child: Text(
                        _outsideEgypt
                            ? 'الموقع ده برّا مصر'
                            : (_gov == null ? '...' : (_mismatch ? 'برّا محافظة ${widget.lockGovernorate}' : _gov!)),
                        style: Tokens.body.copyWith(fontWeight: FontWeight.w700, color: _mismatch || _outsideEgypt ? Colors.white : Tokens.ink),
                      ),
                    ),
                  ),
                ),
                if (_note != null)
                  Positioned(
                    left: Tokens.s3,
                    right: Tokens.s3,
                    top: Tokens.s3 + 52,
                    child: Material(
                      color: Tokens.surface,
                      elevation: 2,
                      borderRadius: BorderRadius.circular(Tokens.rMd),
                      child: Padding(
                        padding: const EdgeInsets.all(Tokens.s3),
                        child: Text(_note!, style: Tokens.body),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(color: Tokens.surface, border: Border(top: BorderSide(color: Tokens.line))),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: (_locator != null && _gov == null) || _mismatch
                    ? null
                    : () => Navigator.of(context).pop(PickedLocation(_center, _gov, _locator == null ? null : GovernorateLocator.nearestArea(_gov!, _center))),
                child: const Text('تأكيد الموقع'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
