import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/di/locator.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/tracking_cubit.dart';
import '../model/trip_tracking.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({
    required this.tripId,
    this.showTiles = true,
    this.navigation = false,
    this.overlay,
    super.key,
  });

  final String tripId;

  /// إيقاف بلاطات الخريطة عند العرض دون اتصال (اختبارات/صور).
  final bool showTiles;

  /// وضع الملاحة للسواق: الخريطة تلاحق موقع الشاحنة وتقرّب عليه،
  /// واللوحة السفلية تعرض المتبقي والوصول المتوقع بدل قائمة المحطات.
  final bool navigation;

  /// بطاقة فوق الخريطة (بيانات المستلم والوجهة) في وضع الملاحة.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrackingCubit>(
      create: (_) => locator<TrackingCubit>(param1: tripId)..startLive(),
      child: _TrackingView(showTiles: showTiles, navigation: navigation, overlay: overlay),
    );
  }
}

class _TrackingView extends StatefulWidget {
  const _TrackingView({required this.showTiles, this.navigation = false, this.overlay});

  final bool showTiles;
  final bool navigation;
  final Widget? overlay;

  @override
  State<_TrackingView> createState() => _TrackingViewState();
}

class _TrackingViewState extends State<_TrackingView> {
  final MapController _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// في وضع الملاحة الكاميرا تلاحق آخر موقع. لو الخريطة لسه ما اتبنتش بنتخطى بهدوء.
  void _follow(LatLng here) {
    if (!widget.navigation) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _map.move(here, _map.camera.zoom);
      } catch (_) {
        // الخريطة لم تُبنَ بعد — المحاولة القادمة مع تحديث الموقع التالي.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          final last = state.lastPosition;
          final tracking = state.tracking;
          if (last != null) _follow(LatLng(last.lat, last.lng));

          return Stack(
            children: [
              Positioned.fill(
                child: last == null
                    ? const ColoredBox(color: Color(0xFFEDF1F6))
                    : _mapSurface(state),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + Tokens.s2,
                left: Tokens.s4,
                right: Tokens.s4,
                child: Row(
                  children: [
                    _GlassButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 7),
                      decoration: BoxDecoration(
                        color: Tokens.surface,
                        borderRadius: BorderRadius.circular(Tokens.rPill),
                        border: Border.all(color: Tokens.line),
                        boxShadow: Tokens.shadowSoft,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Tokens.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(l10n.liveTracking,
                              style: Tokens.caption.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Tokens.s2),
                    _GlassButton(
                      icon: Icons.refresh_rounded,
                      tooltip: l10n.refreshLocation,
                      onTap: () => context.read<TrackingCubit>().refresh(),
                    ),
                  ],
                ),
              ),
              if (widget.overlay != null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 62,
                  left: Tokens.s4,
                  right: Tokens.s4,
                  child: widget.overlay!,
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s3, Tokens.s5, Tokens.s5),
                  decoration: const BoxDecoration(
                    color: Tokens.surface,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
                    boxShadow: Tokens.shadowLifted,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Tokens.line,
                            borderRadius: BorderRadius.circular(Tokens.rPill),
                          ),
                        ),
                      ),
                      const SizedBox(height: Tokens.s4),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tracking == null ? l10n.tracking : statusLabel(l10n, tracking.status),
                                  style: Tokens.h1,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.updatedAt == null
                                      ? ''
                                      : '${l10n.lastUpdate}: ${_time(state.updatedAt!)}',
                                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                ),
                              ],
                            ),
                          ),
                          const ZcIconTile(
                              icon: Icons.local_shipping_outlined, tone: IconTone.brand, size: 44),
                        ],
                      ),
                      const SizedBox(height: Tokens.s4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Tokens.s3, vertical: Tokens.s3),
                        decoration: BoxDecoration(
                          color: Tokens.surfaceMuted,
                          borderRadius: BorderRadius.circular(Tokens.rMd),
                          border: Border.all(color: Tokens.line),
                        ),
                        child: ZcStatStrip(
                          stats: [
                            ZcStat(
                              value: state.route?.remaining != null
                                  ? '${state.route!.remaining!.distanceKm.toStringAsFixed(1)} كم'
                                  : tracking?.distanceToNextStopKm == null
                                      ? '—'
                                      : '${tracking!.distanceToNextStopKm!.toStringAsFixed(1)} كم',
                              label: state.route?.remaining != null ? 'المتبقي على الطريق' : l10n.distanceToNext,
                              icon: Icons.route_outlined,
                            ),
                            ZcStat(
                              value: last?.speedMps == null
                                  ? '—'
                                  : '${(last!.speedMps! * 3.6).toStringAsFixed(0)} كم/س',
                              label: 'السرعة',
                              icon: Icons.speed_outlined,
                            ),
                            if (state.route?.remaining != null)
                              ZcStat(
                                value: _eta(state.route!.remaining!.durationMin),
                                label: 'الوصول المتوقع',
                                icon: Icons.schedule_outlined,
                              )
                            else
                              ZcStat(
                                value: '${tracking?.stops.length ?? 0}',
                                label: 'محطات',
                                icon: Icons.place_outlined,
                              ),
                          ],
                        ),
                      ),
                      if (!widget.navigation && tracking != null && tracking.stops.isNotEmpty) ...[
                        const SizedBox(height: Tokens.s4),
                        _StopsRail(stops: tracking.stops),
                      ],
                      if (last == null) ...[
                        const SizedBox(height: Tokens.s4),
                        ZcStateStrip(
                          title: l10n.noPosition,
                          message: 'لم يصل أي موقع من الشاحنة بعد. اضغط تحديث.',
                          icon: Icons.satellite_alt_outlined,
                          tone: IconTone.neutral,
                        ),
                      ],
                      const SizedBox(height: Tokens.s3),
                      Center(
                        child: Text(
                          widget.showTiles
                              ? '© OpenStreetMap contributors'
                              : 'عرض توضيحي بدون بلاطات الخريطة',
                          style: Tokens.overline.copyWith(color: Tokens.inkFaint),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mapSurface(TrackingState state) {
    final last = state.lastPosition!;
    final route = state.route;
    final trail = (route?.trail.isNotEmpty == true ? route!.trail : state.positions)
        .map((p) => LatLng(p.lat, p.lng))
        .where((p) => p.latitude != 0 && p.longitude != 0)
        .toList(growable: false);
    final planned = (route?.planned?.points ?? const <TripPosition>[])
        .map((p) => LatLng(p.lat, p.lng))
        .where((p) => p.latitude != 0 && p.longitude != 0)
        .toList(growable: false);
    final remaining = (route?.remaining?.points ?? const <TripPosition>[])
        .map((p) => LatLng(p.lat, p.lng))
        .where((p) => p.latitude != 0 && p.longitude != 0)
        .toList(growable: false);
    final stops = state.tracking?.stops ?? const <TripStop>[];

    // الشريط المرئي فوق اللوحة السفلية، حتى لا يقع المسار خلفها.
    const mapPadding = EdgeInsets.fromLTRB(64, 104, 64, 392);
    final here = LatLng(last.lat, last.lng);
    final fitPoints = planned.isNotEmpty
        ? planned
        : (trail.isEmpty ? <LatLng>[here] : trail);

    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: here,
        initialZoom: widget.navigation ? 16 : 11,
        initialCameraFit: !widget.navigation && fitPoints.length > 1
            ? CameraFit.coordinates(coordinates: fitPoints, padding: mapPadding)
            : null,
        backgroundColor: const Color(0xFFEDF1F6),
        interactionOptions: InteractionOptions(
          flags: widget.navigation ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
        ),
      ),
      children: [
        if (widget.showTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.zcargo.zcargo_app',
          ),
        if (!widget.showTiles)
          PolylineLayer(
            polylines: [
              for (var i = 0; i < 14; i++)
                Polyline(
                  points: [
                    LatLng(last.lat - 0.09 + i * 0.013, last.lng - 0.12),
                    LatLng(last.lat - 0.09 + i * 0.013, last.lng + 0.12),
                  ],
                  strokeWidth: 1,
                  color: const Color(0xFFDCE3EC),
                ),
              for (var i = 0; i < 12; i++)
                Polyline(
                  points: [
                    LatLng(last.lat - 0.09, last.lng - 0.10 + i * 0.018),
                    LatLng(last.lat + 0.10, last.lng - 0.10 + i * 0.018),
                  ],
                  strokeWidth: 1,
                  color: const Color(0xFFDCE3EC),
                ),
            ],
          ),
        if (planned.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: planned, strokeWidth: 4, color: Tokens.inkFaint.withValues(alpha: 0.55)),
            ],
          ),
        if (trail.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: trail, strokeWidth: 5, color: Tokens.success),
            ],
          ),
        if (remaining.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: remaining, strokeWidth: 5, color: Tokens.brand),
            ],
          ),
        MarkerLayer(
          markers: [
            if (trail.isNotEmpty)
              Marker(point: trail.first, width: 26, height: 26, child: const _StopDot(done: true)),
            if (stops.length > 1)
              Marker(
                point: trail.length > 1 ? trail.last : LatLng(last.lat, last.lng),
                width: 26,
                height: 26,
                child: const _StopDot(done: false),
              ),
            Marker(
              point: LatLng(last.lat, last.lng),
              width: 54,
              height: 54,
              child: Container(
                decoration: BoxDecoration(
                  color: Tokens.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: Tokens.shadowLifted,
                ),
                child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String _eta(double durationMin) {
    final m = durationMin.round();
    if (m < 60) return '~$m د';
    return '~${m ~/ 60} س ${m % 60} د';
  }
}

class _StopDot extends StatelessWidget {
  const _StopDot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: done ? Tokens.success : Tokens.surface,
        shape: BoxShape.circle,
        border: Border.all(color: done ? Colors.white : Tokens.inkFaint, width: 2),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final String? tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rMd),
          border: Border.all(color: Tokens.line),
          boxShadow: Tokens.shadowSoft,
        ),
        child: tooltip == null
            ? Icon(icon, size: 20, color: Tokens.ink)
            : Tooltip(
                message: tooltip!,
                child: Icon(icon, size: 20, color: Tokens.ink),
              ),
      ),
    );
  }
}

class _StopsRail extends StatelessWidget {
  const _StopsRail({required this.stops});

  final List<TripStop> stops;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stops.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: stops[i].arrivedAt != null ? Tokens.success : Tokens.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: stops[i].arrivedAt != null ? Tokens.success : Tokens.inkFaint,
                        width: 2,
                      ),
                    ),
                  ),
                  if (i != stops.length - 1)
                    Container(width: 2, height: 26, color: Tokens.line),
                ],
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Tokens.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stops[i].kind == 'pickup' ? 'الاستلام' : 'التسليم',
                        style: Tokens.overline.copyWith(color: Tokens.inkSoft),
                      ),
                      Text(stops[i].address ?? '—', style: Tokens.h3),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
