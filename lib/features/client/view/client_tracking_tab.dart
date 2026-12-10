import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/format/order_number.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/model/order.dart';
import '../../trips/view/tracking_page.dart';
import 'client_brand_header.dart';

/// تبويب تتبع الشحنة: الشحنات اللي ليها رحلة قائمة، والضغط يفتح التتبع الحقيقي.
class ClientTrackingTab extends StatefulWidget {
  const ClientTrackingTab({super.key, this.onCreateOrder});

  /// يودّي المستخدم لاختيار خدمة جديدة. لو مش متاح (الصفحة مفتوحة لوحدها) بيرجع خطوة.
  final VoidCallback? onCreateOrder;

  @override
  State<ClientTrackingTab> createState() => _ClientTrackingTabState();
}

class _ClientTrackingTabState extends State<ClientTrackingTab> {
  late Future<List<Order>> _future = _load();
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// البحث بالرقم أو عنوان الاستلام أو التسليم.
  List<Order> _filter(List<Order> orders) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return orders;
    return orders
        .where((o) => [
              o.clientReference ?? '',
              o.pickupAddress ?? '',
              o.dropoffAddress ?? '',
            ].any((v) => v.toLowerCase().contains(q)))
        .toList(growable: false);
  }

  Future<List<Order>> _load() async {
    final result = await locator<OrdersRepository>().list(limit: 100);
    final all = result.valueOrNull;
    if (all == null) throw StateError('load failed');
    final orders = all;
    return orders.where((o) => o.tripId != null && o.tripId!.isNotEmpty).toList(growable: false);
  }

  /// إعادة تحميل آمنة: الحمولة بتتحسب برّه setState عشان مايتبعتش Future ليه.
  void _reload() {
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  static const Map<String, String> _statusAr = <String, String>{
    'draft': 'مسودة',
    'quoted': 'تم التسعير',
    'confirmed': 'مؤكد',
    'assigned': 'تم تعيين الشحنة',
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
      body: Column(
        children: [
          ClientBrandHeader(
            title: 'تتبع الشحنة',
            subtitle: 'موقع الشحنة لحظة بلحظة',
            action: _GlassAction(
              icon: Icons.refresh_rounded,
              tooltip: 'تحديث',
              onTap: _reload,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Order>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'تعذّر التحميل',
                    subtitle: 'تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: _reload,
                  );
                }
                final orders = snap.data ?? const <Order>[];
                if (orders.isEmpty) {
                  return LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: const EdgeInsets.all(Tokens.s4),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight - Tokens.s4 * 2),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: _TrackingEmptyCard(onCreateOrder: widget.onCreateOrder),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final shown = _filter(orders);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
                      child: TextField(
                        controller: _search,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'ابحث برقم الشحنة أو العنوان',
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'مسح البحث',
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          isDense: true,
                        ),
                      ),
                    ),
                    if (shown.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(Tokens.s4),
                            child: Text('لا توجد شحنة مطابقة للبحث', style: TextStyle(fontSize: 14, color: Tokens.inkSoft)),
                          ),
                        ),
                      )
                    else
                      Expanded(child: ListView.separated(
                  padding: const EdgeInsets.all(Tokens.s4),
                  itemCount: shown.length,
                  separatorBuilder: (_, __) => const SizedBox(height: Tokens.s3),
                  itemBuilder: (context, i) => _TrackingCard(
                    order: shown[i],
                    statusAr: _statusAr,
                  ),
                )),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// حالة فاضية في بطاقة بيضاء: أيقونة، عنوان، سطر توضيحي، وزر برتقالي.
class _TrackingEmptyCard extends StatelessWidget {
  const _TrackingEmptyCard({this.onCreateOrder});
  final VoidCallback? onCreateOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s6, Tokens.s5, Tokens.s5),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rXl),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Tokens.brand.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(Tokens.rXl),
              ),
              child: const Icon(Icons.local_shipping_outlined, color: Tokens.brand, size: 34),
            ),
          ),
          const SizedBox(height: Tokens.s4),
          const Text(
            'لا توجد شحنة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Tokens.ink),
          ),
          const SizedBox(height: Tokens.s2),
          const Text(
            'أول ما تتعيّن شاحنة لطلبك هيظهر هنا مع موقعها لحظة بلحظة.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, height: 1.6, color: Tokens.inkSoft),
          ),
          const SizedBox(height: Tokens.s5),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: onCreateOrder ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('اطلب شحنة جديدة'),
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة شحنة في الطريق: رقم الطلب، الحالة، المسار، وزر التتبع.
class _TrackingCard extends StatelessWidget {
  const _TrackingCard({required this.order, required this.statusAr});

  final Order order;
  final Map<String, String> statusAr;

  @override
  Widget build(BuildContext context) {
    final status = statusLabelOf(context, order.tripStatus ?? order.status);
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
        boxShadow: const [BoxShadow(color: Color(0x0A0E1B2C), blurRadius: 10, offset: Offset(0, 4))],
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
                    Text(
                      orderNumber(order.id, clientReference: order.clientReference),
                        style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
                    Text(status, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          RouteLine(
            pickup: order.pickupAddress ?? '—',
            dropoff: order.dropoffAddress ?? '—',
            compact: true,
          ),
          const SizedBox(height: Tokens.s3),
          SizedBox(
            height: 44,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => TrackingPage(tripId: order.tripId!)),
              ),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('تتبع الآن'),
            ),
          ),
        ],
      ),
    );
  }
}

/// زر زجاجي على الهيدر الكحلي.
class _GlassAction extends StatelessWidget {
  const _GlassAction({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
