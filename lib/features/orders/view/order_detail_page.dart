import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/format/order_number.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../l10n/app_localizations.dart';
import '../../trips/view/tracking_page.dart';
import '../cubit/order_detail_cubit.dart';
import '../model/order.dart';
import 'order_rating_card.dart';
import 'order_timeline_card.dart';
import 'shipment_data_card.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, this.initial, super.key});

  final String orderId;
  final Order? initial;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderDetailCubit>(
      create: (_) => locator<OrderDetailCubit>(param1: orderId)..load(),
      child: _OrderDetailView(initial: initial),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({this.initial});

  final Order? initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final order = state.order ?? initial;
          if (order == null) {
            if (state.loading) return const Center(child: CircularProgressIndicator());
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Tokens.s4),
                child: Column(
                  children: [
                    _BackButton(onBack: () => Navigator.of(context).maybePop()),
                    const SizedBox(height: Tokens.s4),
                    ZcStateStrip(
                      title: l10n.errorGeneric,
                      message: state.error?.message,
                      icon: Icons.cloud_off_rounded,
                      tone: IconTone.danger,
                      actionLabel: l10n.retry,
                      onAction: () => context.read<OrderDetailCubit>().load(),
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    height: 262,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const BrandBackdrop(),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                                Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s8 + Tokens.s3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _BackButton(onBack: () => Navigator.of(context).maybePop()),
                                    const Spacer(),
                                    _GlassPill(text: statusLabelOf(context, order.status)),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  orderNumber(order.id, clientReference: order.clientReference),
                                  style: Tokens.caption.copyWith(color: Colors.white70),
                                  textDirection: TextDirection.ltr,
                                ),
                                const SizedBox(height: 2),
                                Text(l10n.orderValue,
                                    style: Tokens.caption.copyWith(color: Colors.white70)),
                                if (order.priceTotal != null)
                                  MoneyText(
                                    amount: order.priceTotal!,
                                    currency: order.currency,
                                    color: Colors.white,
                                    style: Tokens.display.copyWith(color: Colors.white),
                                  )
                                else
                                  Text(l10n.priceOnQuote,
                                      style: Tokens.h1.copyWith(color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: Tokens.s4, vertical: Tokens.s4),
                      decoration: BoxDecoration(
                        color: Tokens.surface,
                        borderRadius: BorderRadius.circular(Tokens.rLg),
                        border: Border.all(color: Tokens.line),
                        boxShadow: Tokens.shadowLifted,
                      ),
                      child: ZcStatStrip(
                        stats: [
                          ZcStat(
                            value: order.displayWeightKg == null
                                ? '—'
                                : order.displayWeightKg! < 1000
                                    ? '${order.displayWeightKg!.toStringAsFixed(0)} كجم'
                                    : '${(order.displayWeightKg! / 1000).toStringAsFixed(1)} طن',
                            label: 'الوزن',
                            icon: Icons.scale_outlined,
                          ),
                          ZcStat(
                            value: order.createdAt == null
                                ? '—'
                                : '${order.createdAt!.day}/${order.createdAt!.month}',
                            label: 'تاريخ الطلب',
                            icon: Icons.event_outlined,
                          ),
                          ZcStat(
                            value: order.tripId == null ? 'لسه' : '١',
                            label: 'رحلة مرتبطة',
                            icon: Icons.route_outlined,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (order.tripId != null) OrderTimelineCard(tripId: order.tripId!),
                        SectionHeader(title: l10n.route),
                        Container(
                          padding: Tokens.cardPadding,
                          decoration: BoxDecoration(
                            color: Tokens.surface,
                            borderRadius: BorderRadius.circular(Tokens.rLg),
                            border: Border.all(color: Tokens.line),
                          ),
                          child: RouteLine(
                            pickup: order.pickupAddress ?? '—',
                            dropoff: order.dropoffAddress ?? '—',
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        if (order.status == 'cancelled')
                          const Padding(
                            padding: EdgeInsets.only(bottom: Tokens.s4),
                            child: ZcStateStrip(
                              title: 'الطلب ملغي',
                              message: 'تم إلغاء الطلب، ولا يمكن تنفيذ رحلة عليه.',
                              icon: Icons.block_outlined,
                              tone: IconTone.danger,
                            ),
                          ),
                        SectionHeader(title: l10n.shipmentDetails),
                        Container(
                          padding: Tokens.cardPadding,
                          decoration: BoxDecoration(
                            color: Tokens.surface,
                            borderRadius: BorderRadius.circular(Tokens.rLg),
                            border: Border.all(color: Tokens.line),
                          ),
                          child: Column(
                            children: [
                              InfoRow(
                                icon: Icons.inventory_2_outlined,
                                label: l10n.cargo,
                                value: order.cargoDescription ?? '—',
                              ),
                              // الوزن العادي بيظهر بس لما مفيش تفصيل أوزان تحت؛
                              // مع الكراتين بنعرضه في الأوزان الثلاثة بدل ما يتكرر.
                              if (order.actualWeightKg == null &&
                                  order.chargeableWeightKg == null) ...[
                                const Divider(height: 20),
                                InfoRow(
                                  icon: Icons.scale_outlined,
                                  label: l10n.weight,
                                  value: order.weightKg == null
                                      ? '—'
                                      : '${order.weightKg!.toStringAsFixed(order.weightKg!.truncateToDouble() == order.weightKg! ? 0 : 1)} كجم',
                                ),
                              ],
                              const Divider(height: 20),
                              InfoRow(
                                icon: Icons.event_outlined,
                                label: 'موعد التحميل',
                                value: order.pickupWindowStart == null
                                    ? 'أقرب وقت متاح'
                                    : () {
                                        final at = order.pickupWindowStart!.toLocal();
                                        String two(int v) => v.toString().padLeft(2, '0');
                                        return '${two(at.day)}/${two(at.month)}/${at.year} — ${two(at.hour)}:${two(at.minute)}';
                                      }(),
                              ),
                              const Divider(height: 20),
                              InfoRow(
                                icon: Icons.confirmation_number_outlined,
                                label: l10n.reference,
                                value: (order.clientReference ?? '').isEmpty ? 'بدون مرجع' : order.clientReference!,
                              ),
                              const Divider(height: 20),
                              InfoRow(
                                icon: Icons.payments_outlined,
                                label: l10n.orderValue,
                                value: order.priceTotal == null
                                    ? l10n.priceOnQuote
                                    : '${order.priceTotal!.toStringAsFixed(2)} ${order.currency}',
                              ),
                              // الكراتين والأوزان جوه نفس كارت بيانات الشحنة،
                              // من غير كارت تاني بنفس العنوان.
                              if (order.boxes.isNotEmpty ||
                                  order.chargeableWeightKg != null ||
                                  order.actualWeightKg != null) ...[
                                const Divider(height: 20),
                                ShipmentDataContent(order: order),
                              ],
                            ],
                          ),
                        ),
                        OrderRatingCard(orderId: order.id, status: order.status),
                        const SizedBox(height: 168),
                      ],
                    ),
                  ),
                ],
              ),
              if (order.tripId != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                        Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s5),
                    decoration: const BoxDecoration(
                      color: Tokens.canvas,
                      border: Border(top: BorderSide(color: Tokens.line)),
                    ),
                    child: SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => TrackingPage(tripId: order.tripId!)),
                        ),
                        icon: const Icon(Icons.near_me_outlined, size: 20),
                        label: Text(l10n.tracking),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'رجوع',
      child: Tooltip(
        message: 'رجوع',
        child: GestureDetector(
      onTap: onBack,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(Tokens.rMd),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
      ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(Tokens.rPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Text(text,
          style: Tokens.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
    );
  }
}
