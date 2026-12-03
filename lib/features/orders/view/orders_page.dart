import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/l10n/status_labels.dart';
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
      appBar: AppBar(title: Text(l10n.orders)),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          return AsyncView(
            loading: state.loading && state.orders.isEmpty,
            error: state.orders.isEmpty ? state.error : null,
            onRetry: () => context.read<OrdersCubit>().refresh(),
            child: state.orders.isEmpty
                ? Center(child: Text(l10n.noOrders))
                : RefreshIndicator(
                    onRefresh: () => context.read<OrdersCubit>().refresh(),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _OrderCard(order: state.orders[index]),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        title: Text(order.clientReference ?? order.id),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (order.pickupAddress != null) Text('${l10n.pickup}: ${order.pickupAddress}'),
            if (order.dropoffAddress != null) Text('${l10n.dropoff}: ${order.dropoffAddress}'),
          ],
        ),
        trailing: Chip(label: Text(statusLabelAr(order.status))),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailPage(orderId: order.id, initial: order),
          ),
        ),
      ),
    );
  }
}
