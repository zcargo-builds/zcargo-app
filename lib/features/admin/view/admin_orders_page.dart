import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/stat_strip.dart';
import 'admin_status_badge.dart';
import '../cubit/admin_orders_cubit.dart';
import '../model/admin_order.dart';
import 'admin_format.dart';
import '../../../core/format/refs.dart';
import 'admin_order_sheet.dart';
import 'admin_scope.dart';
import 'admin_strings.dart';

/// قائمة الطلبات لمكتب العمليات: بحث، تصفية بالحالة، ترتيب، وكثافة عرض.
class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminOrdersCubit>(
      create: (_) => AdminOrdersCubit(AdminScope.of(context))..load(),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  static const List<(String, String)> _statuses = [
    ('all', AdminStrings.all),
    ('scheduled', AdminStrings.scheduled),
    ('assigned', AdminStrings.assigned),
    ('in_transit', AdminStrings.inTransit),
    ('delivered', AdminStrings.delivered),
    ('cancelled', AdminStrings.cancelled),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
        builder: (context, state) {
          final visible = state.visible;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<AdminOrdersCubit>().refresh(),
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
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AdminFormat.thousands(state.orders.length)} ${state.orders.length == 1 ? 'طلب' : 'طلبات'} في المكتب',
                                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(AdminStrings.orders, style: Tokens.display),
                                  ],
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: AdminStrings.refresh,
                                child: GestureDetector(
                                  onTap: () => context.read<AdminOrdersCubit>().refresh(),
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Tokens.brandSoft,
                                      borderRadius: BorderRadius.circular(Tokens.rMd),
                                    ),
                                    child: const Icon(
                                      Icons.refresh_rounded,
                                      color: Tokens.brand,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: TextField(
                            onChanged: context.read<AdminOrdersCubit>().setQuery,
                            style: Tokens.body,
                            decoration: InputDecoration(
                              hintText: AdminStrings.searchHint,
                              hintStyle: Tokens.caption.copyWith(color: Tokens.inkFaint),
                              prefixIcon: const Icon(Icons.search_rounded, size: 20),
                              filled: true,
                              fillColor: Tokens.surfaceMuted,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(Tokens.rMd),
                                borderSide: const BorderSide(color: Tokens.line),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(Tokens.rMd),
                                borderSide: const BorderSide(color: Tokens.line),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(Tokens.rMd),
                                borderSide: const BorderSide(color: Tokens.brand, width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            itemCount: _statuses.length,
                            separatorBuilder: (_, _) => const SizedBox(width: Tokens.s2),
                            itemBuilder: (context, i) {
                              final (value, label) = _statuses[i];
                              final selected = state.statusFilter == value;
                              return GestureDetector(
                                onTap: () => context.read<AdminOrdersCubit>().setStatus(value),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                                  decoration: BoxDecoration(
                                    color: selected ? Tokens.brand : Tokens.surface,
                                    borderRadius: BorderRadius.circular(Tokens.rPill),
                                    border: Border.all(
                                      color: selected ? Tokens.brand : Tokens.line,
                                    ),
                                  ),
                                  child: Text(
                                    label,
                                    style: Tokens.caption.copyWith(
                                      color: selected ? Colors.white : Tokens.ink,
                                      fontWeight:
                                          selected ? FontWeight.w700 : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: Row(
                            children: [
                              _SortChip(
                                label: AdminStrings.newest,
                                selected: state.sort == AdminOrderSort.newest,
                                onTap: () => context
                                    .read<AdminOrdersCubit>()
                                    .setSort(AdminOrderSort.newest),
                              ),
                              const SizedBox(width: Tokens.s2),
                              _SortChip(
                                label: AdminStrings.highestValue,
                                selected: state.sort == AdminOrderSort.amount,
                                onTap: () => context
                                    .read<AdminOrdersCubit>()
                                    .setSort(AdminOrderSort.amount),
                              ),
                              const Spacer(),
                              Semantics(
                                button: true,
                                label: 'تبديل كثافة العرض',
                                child: GestureDetector(
                                  onTap: () => context.read<AdminOrdersCubit>().toggleDensity(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Tokens.s3,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(Tokens.rPill),
                                      border: Border.all(color: Tokens.line),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          state.compact
                                              ? Icons.view_agenda_outlined
                                              : Icons.view_list_outlined,
                                          size: 15,
                                          color: Tokens.inkSoft,
                                        ),
                                        const SizedBox(width: Tokens.s1),
                                        Text(
                                          state.compact ? 'مضغوط' : 'قائمة',
                                          style: Tokens.caption.copyWith(
                                            color: Tokens.inkSoft,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: _SummaryBar(state: state, visibleCount: visible.length),
                        ),
                        const SizedBox(height: Tokens.s3),
                        if (state.error != null && state.orders.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            child: EmptyState(
                              icon: Icons.cloud_off_rounded,
                              title: 'تعذّر تحميل الطلبات',
                              subtitle: state.error!.message,
                              actionLabel: AdminStrings.refresh,
                              onAction: () => context.read<AdminOrdersCubit>().refresh(),
                            ),
                          ),
                        if (!state.loading && state.error == null && visible.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s6),
                            child: EmptyState(
                              icon: Icons.inventory_2_outlined,
                              title: AdminStrings.noOrders,
                              subtitle: AdminStrings.noOrdersHint,
                            ),
                          ),
                        if (state.loading && state.orders.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Tokens.s3),
                    itemBuilder: (context, index) {
                      final order = visible[index];
                      return state.compact
                          ? _CompactOrderCard(order: order)
                          : _OrderCard(order: order);
                    },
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

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Tokens.brandSoft : Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rPill),
          border: Border.all(color: selected ? Tokens.brandSoft : Tokens.line),
        ),
        child: Text(
          label,
          style: Tokens.caption.copyWith(
            color: selected ? Tokens.brandDeep : Tokens.inkSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.state, required this.visibleCount});

  final AdminOrdersState state;
  final int visibleCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: ZcStatStrip(
        stats: [
          ZcStat(value: '$visibleCount', label: AdminStrings.visibleOrders),
          ZcStat(value: AdminFormat.thousands(state.visibleValue), label: AdminStrings.visibleValue),
          ZcStat(value: '${state.unassignedCount}', label: AdminStrings.unassigned),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final AdminOrder order;

  Future<void> _openSheet(BuildContext context) async {
    final cubit = context.read<AdminOrdersCubit>();
    final changed = await showAdminOrderSheet(context, order);
    if (changed == true) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: () => _openSheet(context),
        child: Container(
          padding: Tokens.cardPadding,
          decoration: BoxDecoration(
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
                      order.reference ?? shortRef(order.id),
                      textDirection: TextDirection.ltr,
                      style: Tokens.h3,
                    ),
                  ),
                  AdminStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: Tokens.s1),
              Text(
                order.companyName ?? '—',
                style: Tokens.caption.copyWith(color: Tokens.inkFaint),
              ),
              const SizedBox(height: Tokens.s3),
              RouteLine(
                pickup: order.pickupAddress ?? '—',
                dropoff: order.dropoffAddress ?? '—',
                compact: true,
              ),
              const SizedBox(height: Tokens.s3),
              const Divider(height: 1),
              const SizedBox(height: Tokens.s3),
              ZcStatStrip(
                stats: [
                  ZcStat(value: AdminFormat.weight(order.weightKg), label: AdminStrings.weight),
                  ZcStat(value: AdminFormat.km(order.distanceKm), label: AdminStrings.distance),
                  ZcStat(
                    value: order.amount == null ? '—' : AdminFormat.thousands(order.amount!),
                    label: AdminStrings.amount,
                  ),
                ],
              ),
              const SizedBox(height: Tokens.s3),
              Row(
                children: [
                  ZcIconTile(
                    icon: order.needsAssignment
                        ? Icons.report_gmailerrorred_rounded
                        : Icons.local_shipping_outlined,
                    tone: order.needsAssignment ? IconTone.warning : IconTone.neutral,
                    size: 30,
                    iconSize: 15,
                  ),
                  const SizedBox(width: Tokens.s2),
                  Expanded(
                    child: Text(
                      order.needsAssignment
                          ? 'بلا شاحنة — يحتاج تعيين'
                          : '${order.plate ?? '—'} · ${order.driverName ?? 'بلا سائق'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openSheet(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      order.needsAssignment ? AdminStrings.assign : AdminStrings.changeStatus,
                      style: Tokens.caption.copyWith(
                        color: Tokens.brand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactOrderCard extends StatelessWidget {
  const _CompactOrderCard({required this.order});

  final AdminOrder order;

  Future<void> _openSheet(BuildContext context) async {
    final cubit = context.read<AdminOrdersCubit>();
    final changed = await showAdminOrderSheet(context, order);
    if (changed == true) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rMd),
        onTap: () => _openSheet(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: Tokens.line),
          ),
          child: Row(
            children: [
              Text(order.reference ?? shortRef(order.id), textDirection: TextDirection.ltr, style: Tokens.h3),
              const SizedBox(width: Tokens.s2),
              AdminStatusBadge(status: order.status),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: Text(
                  order.dropoffAddress ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
              ),
              const SizedBox(width: Tokens.s2),
              Text(
                order.amount == null ? '—' : AdminFormat.thousands(order.amount!),
                style: Tokens.caption.copyWith(color: Tokens.brandDeep, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
