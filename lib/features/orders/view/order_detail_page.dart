import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../trips/view/tracking_page.dart';
import '../cubit/order_detail_cubit.dart';
import '../model/order.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, this.initial, super.key});

  final String orderId;
  final Order? initial;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderDetailCubit>(
      create: (_) => locator<OrderDetailCubit>(param1: orderId)..load(),
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderDetails),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          if (state.loading && state.order == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.order == null) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: l10n.errorGeneric,
              subtitle: state.error!.message,
              actionLabel: l10n.retry,
              onAction: () => context.read<OrderDetailCubit>().load(),
            );
          }
          final order = state.order;
          if (order == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s8),
            children: [
              HeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.clientReference ?? order.id,
                            style: Tokens.h2.copyWith(color: Colors.white),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(Tokens.rPill),
                          ),
                          child: Text(
                            statusLabelAr(order.status),
                            style: Tokens.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Tokens.s4),
                    Text(l10n.orderValue, style: Tokens.caption.copyWith(color: Colors.white70)),
                    const SizedBox(height: 2),
                    if (order.priceTotal != null)
                      MoneyText(
                        amount: order.priceTotal!,
                        currency: order.currency,
                        color: Colors.white,
                        style: Tokens.display.copyWith(color: Colors.white, fontSize: 30),
                      )
                    else
                      Text(l10n.priceOnQuote, style: Tokens.h2.copyWith(color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: Tokens.s5),
              SectionHeader(title: l10n.route),
              Container(
                padding: Tokens.cardPadding,
                decoration: BoxDecoration(
                  color: Tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                  border: Border.all(color: Tokens.line),
                ),
                child: RouteLine(
                  pickup: order.pickupAddress ?? '—',
                  dropoff: order.dropoffAddress ?? '—',
                ),
              ),
              const SizedBox(height: Tokens.s5),
              SectionHeader(title: l10n.shipmentDetails),
              Container(
                padding: Tokens.cardPadding,
                decoration: BoxDecoration(
                  color: Tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                  border: Border.all(color: Tokens.line),
                ),
                child: Column(
                  children: [
                    InfoRow(
                      icon: Icons.scale_outlined,
                      label: l10n.weight,
                      value: order.weightKg == null ? '—' : '${order.weightKg!.toStringAsFixed(0)} كجم',
                    ),
                    const Divider(height: 20),
                    InfoRow(
                      icon: Icons.inventory_2_outlined,
                      label: l10n.cargo,
                      value: order.cargoDescription ?? '—',
                    ),
                    const Divider(height: 20),
                    InfoRow(
                      icon: Icons.confirmation_number_outlined,
                      label: l10n.reference,
                      value: order.clientReference ?? order.id,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Tokens.s6),
              if (order.tripId != null)
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => TrackingPage(tripId: order.tripId!)),
                  ),
                  icon: const Icon(Icons.near_me_outlined, size: 20),
                  label: Text(l10n.tracking),
                ),
            ],
          );
        },
      ),
    );
  }
}
