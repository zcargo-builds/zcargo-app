import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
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
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null && state.trips.isEmpty) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: l10n.errorGeneric,
              subtitle: state.error!.message,
              actionLabel: l10n.retry,
              onAction: () => context.read<DriverTripsCubit>().load(),
            );
          }
          if (state.trips.isEmpty) {
            return EmptyState(icon: Icons.local_shipping_outlined, title: l10n.noTrips);
          }
          final active = state.trips.where((t) => t.isActive).length;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<DriverTripsCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s8),
              children: [
                HeroCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.todayTrips, style: Tokens.caption.copyWith(color: Colors.white70)),
                            const SizedBox(height: Tokens.s1),
                            Text(
                              '$active / ${state.trips.length}',
                              style: Tokens.display.copyWith(color: Colors.white, fontSize: 30),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(Tokens.rMd),
                        ),
                        child: const Icon(Icons.local_shipping_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Tokens.s5),
                SectionHeader(title: l10n.myTrips),
                for (final trip in state.trips) ...[
                  _TripCard(trip: trip),
                  const SizedBox(height: Tokens.s3),
                ],
              ],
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
    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trip.orderReference ?? trip.id,
                  style: Tokens.h3,
                  textDirection: TextDirection.ltr,
                ),
              ),
              StatusBadge(status: trip.status),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          RouteLine(
            pickup: trip.pickupAddress ?? '—',
            dropoff: trip.dropoffAddress ?? '—',
            compact: true,
          ),
          if (trip.truckPlate != null) ...[
            const SizedBox(height: Tokens.s3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Tokens.rPill),
                border: Border.all(color: Tokens.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 15, color: Tokens.inkSoft),
                  const SizedBox(width: Tokens.s1),
                  Text(trip.truckPlate!, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                ],
              ),
            ),
          ],
          const SizedBox(height: Tokens.s4),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => TrackingPage(tripId: trip.id)),
                  ),
                  icon: const Icon(Icons.near_me_outlined, size: 18),
                  label: Text(l10n.tracking),
                ),
              ),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: FilledButton(
                  onPressed: () => _showActions(context),
                  child: Text(l10n.nextAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showActions(BuildContext context) async {
    final cubit = context.read<DriverTripsCubit>();
    final l10n = AppLocalizations.of(context);
    final actions = await cubit.actions(trip.id);
    if (!context.mounted) return;
    if (actions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.noActionAvailable)));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: Tokens.s3),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: Tokens.line, borderRadius: BorderRadius.circular(Tokens.rPill)),
            ),
            const SizedBox(height: Tokens.s4),
            for (final a in actions)
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: Tokens.brandSoft, borderRadius: BorderRadius.circular(Tokens.rSm)),
                  child: const Icon(Icons.play_arrow_rounded, color: Tokens.brand, size: 20),
                ),
                title: Text(a.label ?? a.action, style: Tokens.h3),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  cubit.transition(trip.id, a.action);
                },
              ),
            const SizedBox(height: Tokens.s3),
          ],
        ),
      ),
    );
  }
}
