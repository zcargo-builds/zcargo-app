import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/tracking_cubit.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({required this.tripId, this.showTiles = true, super.key});

  final String tripId;

  /// إيقاف بلاطات الخريطة عند العرض دون اتصال (اختبارات/صور).
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrackingCubit>(
      create: (_) => locator<TrackingCubit>(param1: tripId)..start(),
      child: _TrackingView(showTiles: showTiles),
    );
  }
}

class _TrackingView extends StatelessWidget {
  const _TrackingView({required this.showTiles});

  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.tracking, style: Tokens.h2),
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: IconButton(
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ),
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          final last = state.lastPosition;
          if (state.loading && last == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (last == null) {
            return Center(
              child: Text(state.error?.message ?? l10n.noPosition, style: Tokens.body),
            );
          }
          return Stack(
            children: [
              Positioned.fill(child: _map(state)),
              Positioned(
                top: MediaQuery.of(context).padding.top + 68,
                left: Tokens.s4,
                right: Tokens.s4,
                child: _statusCard(context, state, l10n),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _bottomSheet(context, state, l10n),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _map(TrackingState state) {
    final last = state.lastPosition!;
    final trail = state.positions
        .map((p) => LatLng(p.lat, p.lng))
        .where((p) => p.latitude != 0 && p.longitude != 0)
        .toList(growable: false);
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(last.lat, last.lng),
        initialZoom: 11,
        backgroundColor: const Color(0xFFE8EEF4),
      ),
      children: [
        if (showTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.zcargo.zcargo_app',
          ),
        if (trail.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: trail, strokeWidth: 5, color: Tokens.brand.withValues(alpha: 0.85)),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(last.lat, last.lng),
              width: 52,
              height: 52,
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

  Widget _statusCard(BuildContext context, TrackingState state, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        boxShadow: Tokens.shadowLifted,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: Tokens.successSoft, borderRadius: BorderRadius.circular(Tokens.rMd)),
            child: const Icon(Icons.sensors_rounded, color: Tokens.success, size: 20),
          ),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.liveTracking, style: Tokens.h3),
                Text(
                  state.updatedAt == null ? '' : '${l10n.lastUpdate}: ${_time(state.updatedAt!)}',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
          StatusBadge(status: state.tracking?.status ?? 'unknown'),
        ],
      ),
    );
  }

  Widget _bottomSheet(BuildContext context, TrackingState state, AppLocalizations l10n) {
    final last = state.lastPosition!;
    final distance = state.tracking?.distanceToNextStopKm;
    return Container(
      padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s4, Tokens.s5, Tokens.s6),
      decoration: const BoxDecoration(
        color: Colors.white,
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
              decoration: BoxDecoration(color: Tokens.line, borderRadius: BorderRadius.circular(Tokens.rPill)),
            ),
          ),
          const SizedBox(height: Tokens.s4),
          Row(
            children: [
              Expanded(
                child: _metric(
                  icon: Icons.route_outlined,
                  label: l10n.distanceToNext,
                  value: distance == null ? '—' : '${distance.toStringAsFixed(1)} كم',
                ),
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: _metric(
                  icon: Icons.speed_rounded,
                  label: l10n.speed,
                  value: last.speedMps == null ? '—' : '${(last.speedMps! * 3.6).toStringAsFixed(0)} كم/س',
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s4),
          Container(
            padding: const EdgeInsets.all(Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location_rounded, size: 16, color: Tokens.inkSoft),
                const SizedBox(width: Tokens.s2),
                Text(
                  '${last.lat.toStringAsFixed(4)}, ${last.lng.toStringAsFixed(4)}',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  textDirection: TextDirection.ltr,
                ),
                const Spacer(),
                Text(l10n.openStreetMap, style: Tokens.caption.copyWith(color: Tokens.inkFaint)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric({required IconData icon, required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Tokens.brand),
          const SizedBox(height: Tokens.s2),
          Text(label, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
          const SizedBox(height: 2),
          Text(value, style: Tokens.h3),
        ],
      ),
    );
  }

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';
}
