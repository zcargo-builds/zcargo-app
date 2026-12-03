import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/l10n/status_labels.dart';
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
      appBar: AppBar(title: Text(l10n.orderDetails)),
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          return AsyncView(
            loading: state.loading,
            error: state.error,
            onRetry: () => context.read<OrderDetailCubit>().load(),
            child: state.order == null
                ? const SizedBox.shrink()
                : _body(context, state.order!, l10n),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, Order order, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(order.clientReference ?? order.id,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _row(l10n.status, statusLabelAr(order.status)),
        if (order.pickupAddress != null) _row(l10n.pickup, order.pickupAddress!),
        if (order.dropoffAddress != null) _row(l10n.dropoff, order.dropoffAddress!),
        if (order.weightKg != null) _row(l10n.weight, order.weightKg!.toStringAsFixed(0)),
        if (order.cargoDescription != null) _row(l10n.cargo, order.cargoDescription!),
        if (order.priceTotal != null)
          _row(l10n.price, '${order.priceTotal!.toStringAsFixed(2)} ${order.currency}'),
        const SizedBox(height: 20),
        if (order.tripId != null)
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TrackingPage(tripId: order.tripId!),
              ),
            ),
            icon: const Icon(Icons.local_shipping_outlined),
            label: Text(l10n.tracking),
          ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
