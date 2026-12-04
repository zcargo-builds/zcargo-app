import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/model/order.dart';
import '../../trips/view/tracking_page.dart';

/// تبويب تتبع الشحنة: الشحنات اللي ليها رحلة قائمة، والضغط يفتح التتبع الحقيقي.
class ClientTrackingTab extends StatefulWidget {
  const ClientTrackingTab({super.key});

  @override
  State<ClientTrackingTab> createState() => _ClientTrackingTabState();
}

class _ClientTrackingTabState extends State<ClientTrackingTab> {
  late Future<List<Order>> _future = _load();

  Future<List<Order>> _load() async {
    final result = await locator<OrdersRepository>().list(limit: 100);
    final orders = result.valueOrNull ?? const <Order>[];
    return orders.where((o) => o.tripId != null && o.tripId!.isNotEmpty).toList(growable: false);
  }

  static const Map<String, String> _statusAr = <String, String>{
    'draft': 'مسودة',
    'quoted': 'تم التسعير',
    'confirmed': 'مؤكد',
    'assigned': 'تم تعيين شاحنة',
    'in_progress': 'في الطريق',
    'delivered': 'تم التسليم',
    'cancelled': 'ملغي',
    'pending': 'بانتظار البدء',
    'completed': 'مكتملة',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: AppBar(
        backgroundColor: Tokens.surfaceMuted,
        elevation: 0,
        title: Text('تتبع الشحنة', style: Tokens.h2),
        actions: [
          IconButton(
            onPressed: () => setState(() => _future = _load()),
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data ?? const <Order>[];
          if (orders.isEmpty) {
            return const EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'مفيش شحنات في الطريق',
              subtitle: 'أول ما تتعيّن شاحنة لطلبك هيظهر هنا مع التتبع اللحظي.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(Tokens.s4),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: Tokens.s3),
            itemBuilder: (context, i) {
              final o = orders[i];
              final status = _statusAr[o.tripStatus ?? o.status] ?? (o.tripStatus ?? o.status);
              return Container(
                padding: const EdgeInsets.all(Tokens.s3),
                decoration: BoxDecoration(
                  color: Tokens.surface,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                  border: Border.all(color: Tokens.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const ZcIconTile(icon: Icons.local_shipping_outlined, tone: IconTone.brand),
                        const SizedBox(width: Tokens.s2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(status, style: Tokens.h3),
                              if (o.clientReference != null)
                                Text(o.clientReference!, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Tokens.s2),
                    Text('${o.pickupAddress ?? '—'} → ${o.dropoffAddress ?? '—'}',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: Tokens.s3),
                    SizedBox(
                      height: 44,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => TrackingPage(tripId: o.tripId!)),
                        ),
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text('تتبع الآن'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
