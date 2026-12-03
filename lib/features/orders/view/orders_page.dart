import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/orders_cubit.dart';
import '../model/order.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersCubit>(
      create: (_) => locator<OrdersCubit>()..load(),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final active = state.orders.where((o) => o.status != 'delivered' && o.status != 'closed').length;
          final inTransit = state.orders.where((o) => o.status == 'in_transit').length;
          final done = state.orders.where((o) => o.status == 'delivered').length;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<OrdersCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.greeting, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                                    const SizedBox(height: 2),
                                    Text(l10n.orders, style: Tokens.display),
                                  ],
                                ),
                              ),
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Tokens.brandSoft,
                                  borderRadius: BorderRadius.circular(Tokens.rMd),
                                ),
                                child: const Icon(Icons.notifications_none_rounded, color: Tokens.brand),
                              ),
                            ],
                          ),
                          const SizedBox(height: Tokens.s4),
                          HeroCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.activeShipments, style: Tokens.caption.copyWith(color: Colors.white70)),
                                const SizedBox(height: Tokens.s1),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$active',
                                      style: Tokens.display.copyWith(color: Colors.white, fontSize: 34),
                                    ),
                                    const SizedBox(width: Tokens.s2),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text(l10n.shipmentUnit, style: Tokens.caption.copyWith(color: Colors.white70)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: Tokens.s3),
                                Row(
                                  children: [
                                    _pill(l10n.inTransit, inTransit),
                                    const SizedBox(width: Tokens.s2),
                                    _pill(l10n.delivered, done),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Tokens.s5),
                          SectionHeader(title: l10n.recentOrders),
                          if (state.loading && state.orders.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          if (!state.loading && state.error != null && state.orders.isEmpty)
                            EmptyState(
                              icon: Icons.cloud_off_rounded,
                              title: l10n.errorGeneric,
                              subtitle: state.error!.message,
                              actionLabel: l10n.retry,
                              onAction: () => context.read<OrdersCubit>().refresh(),
                            ),
                          if (!state.loading && state.error == null && state.orders.isEmpty)
                            EmptyState(
                              icon: Icons.inventory_2_outlined,
                              title: l10n.noOrders,
                              subtitle: l10n.noOrdersHint,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.separated(
                    itemCount: state.orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Tokens.s3),
                    itemBuilder: (context, index) => OrderCard(order: state.orders[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _pill(String label, int count) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(Tokens.rPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: Tokens.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(width: Tokens.s1),
            Text(label, style: Tokens.caption.copyWith(color: Colors.white, fontSize: 11.5)),
          ],
        ),
      );
}

class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => OrderDetailPage(orderId: order.id, initial: order)),
        ),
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
                      order.clientReference ?? order.id,
                      style: Tokens.h3,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  StatusBadge(status: order.status),
                ],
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
              Row(
                children: [
                  const Icon(Icons.scale_outlined, size: 15, color: Tokens.inkFaint),
                  const SizedBox(width: Tokens.s1),
                  Text(
                    order.weightKg == null ? '—' : '${order.weightKg!.toStringAsFixed(0)} كجم',
                    style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  ),
                  const Spacer(),
                  if (order.priceTotal != null)
                    MoneyText(amount: order.priceTotal!, style: Tokens.h3, color: Tokens.brandDeep),
                  const SizedBox(width: Tokens.s2),
                  Text(
                    l10n.details,
                    style: Tokens.caption.copyWith(color: Tokens.brand, fontWeight: FontWeight.w700),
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
