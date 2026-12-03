import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../trips/view/tracking_page.dart';
import '../cubit/driver_trips_cubit.dart';
import '../model/driver_trip.dart';

class DriverTripsPage extends StatelessWidget {
  const DriverTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DriverTripsCubit>(
      create: (_) => locator<DriverTripsCubit>()..load(),
      child: const _DriverTripsView(),
    );
  }
}

class _DriverTripsView extends StatelessWidget {
  const _DriverTripsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverTrips)),
      body: BlocBuilder<DriverTripsCubit, DriverTripsState>(
        builder: (context, state) {
          return AsyncView(
            loading: state.loading,
            error: state.error,
            onRetry: () => context.read<DriverTripsCubit>().load(),
            child: state.trips.isEmpty
                ? Center(child: Text(l10n.noTrips))
                : RefreshIndicator(
                    onRefresh: () => context.read<DriverTripsCubit>().load(),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.trips.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _TripCard(trip: state.trips[i]),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final DriverTrip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(trip.orderReference ?? trip.id)),
                Chip(label: Text(statusLabelAr(trip.status))),
              ],
            ),
            if (trip.pickupAddress != null) Text('${l10n.pickup}: ${trip.pickupAddress}'),
            if (trip.dropoffAddress != null) Text('${l10n.dropoff}: ${trip.dropoffAddress}'),
            if (trip.truckPlate != null) Text('${l10n.truck}: ${trip.truckPlate}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TrackingPage(tripId: trip.id),
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.tracking),
                ),
                FilledButton(
                  onPressed: () => _showActions(context),
                  child: Text(l10n.nextAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showActions(BuildContext context) async {
    final cubit = context.read<DriverTripsCubit>();
    final actions = await cubit.actions(trip.id);
    if (!context.mounted) return;
    if (actions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يوجد إجراء متاح')));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: actions
              .map((a) => ListTile(
                    leading: const Icon(Icons.play_arrow),
                    title: Text(a.label ?? a.action),
                    onTap: () {
                      Navigator.of(context).pop();
                      cubit.transition(trip.id, a.action);
                    },
                  ))
              .toList(growable: false),
        ),
      ),
    );
  }
}
