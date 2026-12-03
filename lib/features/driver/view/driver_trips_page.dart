import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/chip_row.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/image_slot.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/driver_trips_cubit.dart';
import '../model/driver_photos.dart';
import '../model/driver_trip.dart';
import 'driver_gate.dart';
import 'driver_trip_detail_page.dart';
import 'driver_widgets.dart';

class DriverTripsPage extends StatelessWidget {
  const DriverTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverGate(
      child: BlocProvider<DriverTripsCubit>(
        create: (_) => locator<DriverTripsCubit>()..load(),
        child: const _DriverTripsView(),
      ),
    );
  }
}

class _DriverTripsView extends StatelessWidget {
  const _DriverTripsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: BlocBuilder<DriverTripsCubit, DriverTripsState>(
        builder: (context, state) {
          final cubit = context.read<DriverTripsCubit>();
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null && state.trips.isEmpty) {
            return _FullError(message: state.error!.message, onRetry: cubit.load);
          }
          final visible = state.visible;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.only(bottom: Tokens.s8),
              children: [
                _Header(state: state),
                const SizedBox(height: Tokens.s4),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
                    child: ZcStateStrip(
                      title: 'تعذّر تحديث الرحلات',
                      message: 'تعرض القائمة آخر بيانات وصلت. اسحب للأسفل أو أعد المحاولة.',
                      icon: Icons.cloud_off_outlined,
                      tone: IconTone.warning,
                      actionLabel: 'إعادة',
                      onAction: cubit.load,
                    ),
                  ),
                _Search(onChanged: cubit.setQuery),
                const SizedBox(height: Tokens.s3),
                ZcChipRow(chips: [
                  _chip('الكل', state.trips.length, TripFilter.all, state, cubit),
                  _chip('جارية', state.activeCount, TripFilter.active, state, cubit),
                  _chip('مسلَّمة', state.doneCount, TripFilter.done, state, cubit),
                  if (state.exceptionCount > 0)
                    _chip('متعذّرة', state.exceptionCount, TripFilter.exception, state, cubit),
                ]),
                _Tools(state: state),
                if (visible.isEmpty)
                  _Empty(filtered: state.trips.isNotEmpty, onClear: () {
                    cubit
                      ..setFilter(TripFilter.all)
                      ..setQuery('');
                  })
                else
                  for (final t in visible)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
                      child: TripCard(
                        trip: t,
                        compact: state.compact,
                        onOpen: () => _open(context, t),
                        onAction: t.isActive ? () => _open(context, t) : null,
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  ZcChipItem _chip(String label, int n, TripFilter f, DriverTripsState s, DriverTripsCubit c) =>
      ZcChipItem(label: '$label $n', selected: s.filter == f, onTap: () => c.setFilter(f));

  void _open(BuildContext context, DriverTrip trip) {
    final cubit = context.read<DriverTripsCubit>();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider<DriverTripsCubit>.value(
        value: cubit,
        child: DriverTripDetailPage(tripId: trip.id),
      ),
    ));
  }
}

/// صورة هيرو + بطاقة أرقام تتداخل معها (طبقتان: صورة بتعتيم وسطح أبيض).
class _Header extends StatelessWidget {
  const _Header({required this.state});

  final DriverTripsState state;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ZcImageSlot(
          image: DriverPhotos.highway,
          height: 210,
          radius: 0,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 44),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('رحلاتي', style: Tokens.display.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  state.activeCount == 0
                      ? 'لا توجد رحلات جارية الآن'
                      : '${state.activeCount} رحلة جارية من ${state.trips.length}',
                  style: Tokens.body.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 172, left: Tokens.s4, right: Tokens.s4),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: Tokens.s4, horizontal: Tokens.s2),
            decoration: BoxDecoration(
              color: Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.rLg),
              boxShadow: Tokens.shadowLifted,
            ),
            child: ZcStatStrip(stats: [
              ZcStat(value: '${state.activeCount}', label: 'جارية', icon: Icons.local_shipping_outlined),
              ZcStat(value: '${state.doneCount}', label: 'مسلَّمة', icon: Icons.check_circle_outline),
              ZcStat(value: fmtMoney(state.codPending), label: 'تحصيل متوقع', icon: Icons.payments_outlined),
            ]),
          ),
        ),
        // يحجز ارتفاع البطاقة المتداخلة داخل الـStack.
        const SizedBox(height: 262, width: double.infinity),
      ],
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'ابحث بالمرجع أو اللوحة أو المدينة',
          prefixIcon: const Icon(Icons.search, color: Tokens.inkFaint),
          filled: true,
          fillColor: Tokens.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: Tokens.s3),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            borderSide: const BorderSide(color: Tokens.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            borderSide: const BorderSide(color: Tokens.line),
          ),
        ),
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools({required this.state});

  final DriverTripsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DriverTripsCubit>();
    final sortLabel = switch (state.sort) {
      TripSort.newest => 'الأحدث',
      TripSort.fare => 'الأعلى أجرة',
      TripSort.weight => 'الأثقل',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s1),
      child: Row(
        children: [
          Expanded(
            child: Text('${state.visible.length} رحلة', style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
          ),
          PopupMenuButton<TripSort>(
            tooltip: 'ترتيب',
            onSelected: cubit.setSort,
            itemBuilder: (_) => const [
              PopupMenuItem(value: TripSort.newest, child: Text('الأحدث')),
              PopupMenuItem(value: TripSort.fare, child: Text('الأعلى أجرة')),
              PopupMenuItem(value: TripSort.weight, child: Text('الأثقل')),
            ],
            child: Row(
              children: [
                const Icon(Icons.swap_vert, size: 18, color: Tokens.inkSoft),
                const SizedBox(width: Tokens.s1),
                Text(sortLabel, style: Tokens.caption.copyWith(color: Tokens.ink, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'الكثافة',
            onPressed: cubit.toggleDensity,
            icon: Icon(state.compact ? Icons.view_agenda_outlined : Icons.view_headline,
                size: 20, color: Tokens.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.filtered, required this.onClear});

  final bool filtered;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s6, Tokens.s8, Tokens.s6, Tokens.s6),
      child: Column(
        children: [
          ZcIconTile(
            icon: filtered ? Icons.filter_alt_off_outlined : Icons.local_shipping_outlined,
            size: 64,
            iconSize: 30,
          ),
          const SizedBox(height: Tokens.s4),
          Text(filtered ? 'لا رحلات بهذه التصفية' : 'لا توجد رحلات مُسندة لك',
              style: Tokens.h2, textAlign: TextAlign.center),
          const SizedBox(height: Tokens.s2),
          Text(
            filtered
                ? 'غيّر الشريحة أو امسح البحث لعرض كل الرحلات.'
                : 'عند إسناد رحلة لك من المشغّل تظهر هنا مع المسار والحمولة والأجرة.',
            style: Tokens.body.copyWith(color: Tokens.inkSoft),
            textAlign: TextAlign.center,
          ),
          if (filtered) ...[
            const SizedBox(height: Tokens.s4),
            OutlinedButton(onPressed: onClear, child: const Text('عرض الكل')),
          ],
        ],
      ),
    );
  }
}

class _FullError extends StatelessWidget {
  const _FullError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Tokens.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ZcIconTile(icon: Icons.cloud_off_outlined, tone: IconTone.warning, size: 64, iconSize: 30),
            const SizedBox(height: Tokens.s4),
            Text('تعذّر تحميل رحلاتك', style: Tokens.h2),
            const SizedBox(height: Tokens.s2),
            Text(message == 'network_unavailable' ? 'تأكد من الاتصال بالإنترنت ثم أعد المحاولة.' : message,
                style: Tokens.body.copyWith(color: Tokens.inkSoft), textAlign: TextAlign.center),
            const SizedBox(height: Tokens.s4),
            FilledButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
          ],
        ),
      ),
    );
  }
}
