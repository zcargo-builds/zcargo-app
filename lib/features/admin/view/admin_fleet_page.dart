import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_fleet_cubit.dart';
import '../model/document.dart';
import '../model/fleet.dart';
import 'admin_format.dart';
import 'admin_reason_dialog.dart';
import 'admin_scope.dart';
import '../../../l10n/app_localizations.dart';

/// الأسطول: شاحنات بأدائها، سائقون بحالتهم، وفئات الشاحنات بأسعارها.
class AdminFleetPage extends StatelessWidget {
  const AdminFleetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminFleetCubit>(
      create: (_) => AdminFleetCubit(AdminScope.of(context))..load(),
      child: const _FleetView(),
    );
  }
}

enum _FleetTab { trucks, drivers, types, documents }

class _FleetView extends StatefulWidget {
  const _FleetView();

  @override
  State<_FleetView> createState() => _FleetViewState();
}

class _FleetViewState extends State<_FleetView> {
  _FleetTab _tab = _FleetTab.trucks;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<AdminFleetCubit, AdminFleetState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<AdminFleetCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.trucks.length} ${state.trucks.length == 1 ? 'شاحنة' : 'شاحنات'} · ${state.activeDrivers} سائق نشط',
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              ),
                              const SizedBox(height: 2),
                              Text(l10n.adminFleet, style: Tokens.display),
                            ],
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: _Tabs(
                            value: _tab,
                            onChanged: (tab) => setState(() => _tab = tab),
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        if (state.loading && state.trucks.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (state.error != null && state.trucks.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            child: ZcStateStrip(
                              title: 'تعذّر تحميل الأسطول',
                              message: state.error!.message,
                              icon: Icons.cloud_off_rounded,
                              tone: IconTone.danger,
                              actionLabel: l10n.adminRefresh,
                              onAction: () => context.read<AdminFleetCubit>().refresh(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.list(
                    children: [
                      switch (_tab) {
                        _FleetTab.trucks => _TrucksTab(state: state),
                        _FleetTab.drivers => _DriversTab(state: state),
                        _FleetTab.types => _TypesTab(state: state),
                        _FleetTab.documents => _DocumentsTab(state: state),
                      },
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.value, required this.onChanged});

  final _FleetTab value;
  final ValueChanged<_FleetTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (_FleetTab.trucks, l10n.adminTrucks),
      (_FleetTab.drivers, l10n.adminDrivers),
      (_FleetTab.types, l10n.adminTruckClasses),
      (_FleetTab.documents, l10n.adminDocuments),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Row(
        children: [
          for (final (tab, label) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(tab),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: value == tab ? Tokens.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(Tokens.rSm),
                    border: Border.all(
                      color: value == tab ? Tokens.line : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Tokens.caption.copyWith(
                      color: value == tab ? Tokens.ink : Tokens.inkSoft,
                      fontWeight: value == tab ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrucksTab extends StatelessWidget {
  const _TrucksTab({required this.state});

  final AdminFleetState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.trucks.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Tokens.s6),
        child: EmptyState(
          icon: Icons.local_shipping_outlined,
          title: l10n.adminNoFleet,
          subtitle: 'أضف شاحنة من حساب الشركة لتظهر هنا بأدائها',
        ),
      );
    }
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s3),
          decoration: BoxDecoration(
            color: Tokens.surfaceMuted,
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: Tokens.line),
          ),
          child: ZcStatStrip(
            stats: [
              ZcStat(value: '${state.trucks.length}', label: 'شاحنة'),
              ZcStat(
                value: AdminFormat.percent(state.averageUtilisation),
                label: l10n.adminUtilisation,
              ),
              ZcStat(
                value: AdminFormat.thousands(state.fleetRevenue),
                label: l10n.adminRevenue,
              ),
            ],
          ),
        ),
        const SizedBox(height: Tokens.s3),
        for (var i = 0; i < state.trucks.length; i++) ...[
          if (i > 0) const SizedBox(height: Tokens.s3),
          _TruckCard(truck: state.trucks[i]),
        ],
      ],
    );
  }
}

class _TruckCard extends StatelessWidget {
  const _TruckCard({required this.truck});

  final FleetTruck truck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final utilisation = (truck.utilisationPct ?? 0) / 100;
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
              const ZcIconTile(
                icon: Icons.local_shipping_outlined,
                tone: IconTone.info,
                size: 38,
                iconSize: 18,
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(truck.plate, style: Tokens.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${truck.trips} رحلة · ${truck.completed} مكتملة',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              Text(
                AdminFormat.thousands(truck.revenue),
                style: Tokens.h3.copyWith(color: Tokens.brandDeep),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                  child: LinearProgressIndicator(
                    value: utilisation.clamp(0, 1),
                    minHeight: 6,
                    backgroundColor: Tokens.line,
                    valueColor: const AlwaysStoppedAnimation<Color>(Tokens.brand),
                  ),
                ),
              ),
              const SizedBox(width: Tokens.s2),
              Text(
                '${l10n.adminUtilisation} ${AdminFormat.percent(truck.utilisationPct)}',
                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriversTab extends StatelessWidget {
  const _DriversTab({required this.state});

  final AdminFleetState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.drivers.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Tokens.s6),
        child: EmptyState(
          icon: Icons.person_outline,
          title: l10n.adminNoDrivers,
          subtitle: 'يظهر السائق بعد تفعيل حسابه من الشركة',
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < state.drivers.length; i++) ...[
          if (i > 0) const SizedBox(height: Tokens.s3),
          _DriverCard(driver: state.drivers[i]),
        ],
      ],
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver});

  final DriverRow driver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = driver.isActive;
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
              ZcIconTile(
                icon: Icons.person_outline,
                tone: active ? IconTone.success : IconTone.danger,
                size: 38,
                iconSize: 18,
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(driver.name, style: Tokens.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${driver.trips} رحلة · ${driver.completed} مكتملة',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? Tokens.successSoft : Tokens.dangerSoft,
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                ),
                child: Text(
                  active ? 'نشط' : 'موقوف',
                  style: Tokens.caption.copyWith(
                    color: active ? Tokens.success : Tokens.danger,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          ZcStatStrip(
            stats: [
              ZcStat(
                value: driver.rating == null ? '—' : driver.rating!.toStringAsFixed(1),
                label: l10n.adminRating,
              ),
              ZcStat(value: AdminFormat.percent(driver.onTimePct), label: l10n.adminOnTime),
              ZcStat(
                value: AdminFormat.thousands(driver.earnings),
                label: l10n.adminEarnings,
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton(
              onPressed: () => _changeStatus(context),
              child: Text(active ? l10n.adminSuspend : l10n.adminActivate),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminFleetCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final next = driver.isActive ? 'suspended' : 'active';
    final reason = await askAdminReason(
      context,
      title: '${driver.isActive ? l10n.adminSuspend : l10n.adminActivate} ${driver.name}',
      actionLabel: driver.isActive ? l10n.adminSuspend : l10n.adminActivate,
    );
    if (reason == null) return;
    final error = await cubit.setDriverStatus(driver, next, reason);
    messenger.showSnackBar(
      SnackBar(content: Text(error == null ? 'تم تحديث حالة السائق' : error.message)),
    );
  }
}

class _TypesTab extends StatelessWidget {
  const _TypesTab({required this.state});

  final AdminFleetState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.types.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Tokens.s6),
        child: EmptyState(
          icon: Icons.category_outlined,
          title: l10n.adminNoTypes,
          subtitle: 'فئات الشاحنات تأتي من جدول truck_types في الخادم',
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < state.types.length; i++) ...[
          if (i > 0) const SizedBox(height: Tokens.s3),
          _TypeCard(type: state.types[i]),
        ],
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.type});

  final TruckType type;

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
              const ZcIconTile(
                icon: Icons.local_shipping_outlined,
                tone: IconTone.brand,
                size: 38,
                iconSize: 18,
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.nameAr, style: Tokens.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.adminCapacity} ${AdminFormat.weight(type.maxWeightKg)}'
                      '${type.maxVolumeM3 == null ? '' : ' · ${type.maxVolumeM3!.toStringAsFixed(0)} م³'}',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              if (type.isRefrigerated)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Tokens.infoSoft,
                    borderRadius: BorderRadius.circular(Tokens.rPill),
                  ),
                  child: Text(
                    l10n.adminRefrigerated,
                    style: Tokens.caption.copyWith(
                      color: Tokens.info,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          if (type.hasPricing)
            ZcStatStrip(
              stats: [
                ZcStat(
                  value: AdminFormat.thousands(type.baseFare ?? 0),
                  label: l10n.adminBaseFare,
                ),
                ZcStat(
                  value: AdminFormat.thousands(type.perKm ?? 0),
                  label: l10n.adminPerKm,
                ),
                ZcStat(
                  value: AdminFormat.thousands(type.perTonOverFirst ?? 0),
                  label: l10n.adminPerTonOverFirst,
                ),
              ],
            )
          else
            ZcStateStrip(
              title: l10n.adminNoPricing,
              message: 'حدّد أجرة الفئة من إعدادات التسعير في الخادم لتظهر هنا',
              icon: Icons.price_change_outlined,
              tone: IconTone.neutral,
            ),
        ],
      ),
    );
  }
}

/// المستندات: كل مستند سائق/شاحنة اترفع ولسه محتاج قرار مشغّل.
class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab({required this.state});

  final AdminFleetState state;

  Future<void> _decide(BuildContext context, AdminDocument document, {required bool accept}) async {
    final cubit = context.read<AdminFleetCubit>();
    String? note;
    if (!accept) {
      note = await askAdminReason(
        context,
        title: 'رفض ${document.docTypeLabel}',
        actionLabel: 'رفض المستند',
      );
      if (note == null) return;
    }
    final error = await cubit.reviewDocument(document, accept: accept, note: note);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error == null
          ? (accept ? 'تم قبول المستند' : 'تم رفض المستند')
          : 'تعذر حفظ القرار (${error.code})'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final awaiting = state.awaitingReview;
    if (awaiting.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: Tokens.s6),
        child: EmptyState(
          icon: Icons.verified_outlined,
          title: 'مفيش مستندات مستنية مراجعة',
          subtitle: 'أي مستند جديد يرفعه السواق هيظهر هنا لحد ما تقبله أو ترفضه',
        ),
      );
    }
    return Column(
      children: [
        for (final document in awaiting)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.s3),
            child: Container(
              padding: Tokens.cardPadding,
              decoration: BoxDecoration(
                color: Tokens.surface,
                borderRadius: BorderRadius.circular(Tokens.rLg),
                border: Border.all(color: Tokens.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ZcIconTile(
                        icon: document.kind == 'truck_document'
                            ? Icons.local_shipping_outlined
                            : Icons.badge_outlined,
                        tone: IconTone.neutral,
                      ),
                      const SizedBox(width: Tokens.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(document.docTypeLabel, style: Tokens.h3),
                            Text(
                              '${document.kindLabel} · ${document.fileName ?? '—'}',
                              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Tokens.s3),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _decide(context, document, accept: false),
                          child: const Text('رفض'),
                        ),
                      ),
                      const SizedBox(width: Tokens.s2),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _decide(context, document, accept: true),
                          child: const Text('قبول'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
