import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/l10n/status_labels.dart';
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
      appBar: AppBar(title: Text(l10n.tracking)),
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          final last = state.lastPosition;
          return AsyncView(
            loading: state.loading && last == null,
            error: last == null ? state.error : null,
            onRetry: () => context.read<TrackingCubit>().refresh(),
            child: Column(
              children: [
                Expanded(
                  child: last == null
                      ? Center(child: Text(l10n.noPosition))
                      : _map(state),
                ),
                _footer(context, state, l10n),
              ],
            ),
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
              Polyline(points: trail, strokeWidth: 4, color: Colors.blueAccent),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(last.lat, last.lng),
              width: 44,
              height: 44,
              child: const Icon(Icons.local_shipping, size: 36, color: Colors.deepOrange),
            ),
          ],
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, TrackingState state, AppLocalizations l10n) {
    final tracking = state.tracking;
    final last = state.lastPosition;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Colors.green),
              const SizedBox(width: 6),
              Text('${l10n.live} • ${statusLabelAr(tracking?.status ?? '')}'),
              const Spacer(),
              if (state.updatedAt != null)
                Text(
                  '${l10n.lastUpdate}: ${_time(state.updatedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
          if (last != null) ...[
            const SizedBox(height: 6),
            Text('${last.lat.toStringAsFixed(4)}, ${last.lng.toStringAsFixed(4)}'),
          ],
          if (tracking?.distanceToNextStopKm != null) ...[
            const SizedBox(height: 6),
            Text('${tracking!.distanceToNextStopKm!.toStringAsFixed(1)} كم للمحطة القادمة'),
          ],
        ],
      ),
    );
  }

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';
}
