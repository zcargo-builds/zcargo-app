import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/images.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/orders_cubit.dart';
import '../model/order.dart';
import 'order_detail_page.dart';
import '../../client/view/client_greeting.dart';
import '../../client/view/notifications_page.dart';
import '../../client/view/client_brand_header.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/user_role.dart';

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

enum _StatusFilter { all, active, delivered }
enum _Sort { newest, amount }

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  final _search = TextEditingController();
  _StatusFilter _filter = _StatusFilter.all;
  _Sort _sort = _Sort.newest;
  bool _compact = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Order> _visible(List<Order> orders) {
    final q = _search.text.trim().toLowerCase();
    final list = orders.where((o) {
      final matchesQuery = q.isEmpty ||
          (o.clientReference ?? '').toLowerCase().contains(q) ||
          o.id.toLowerCase().contains(q) ||
          (o.pickupAddress ?? '').toLowerCase().contains(q) ||
          (o.dropoffAddress ?? '').toLowerCase().contains(q);
      final matchesFilter = switch (_filter) {
        _StatusFilter.all => true,
        _StatusFilter.active => o.status != 'delivered' && o.status != 'closed' && o.status != 'cancelled',
        _StatusFilter.delivered => o.status == 'delivered' || o.status == 'closed',
      };
      return matchesQuery && matchesFilter;
    }).toList();
    if (_sort == _Sort.amount) {
      list.sort((a, b) => (b.priceTotal ?? 0).compareTo(a.priceTotal ?? 0));
    } else {
      list.sort((a, b) => (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final orders = state.orders;
          final active = orders.where((o) => o.status != 'delivered' && o.status != 'closed').length;
          const onRoad = {
            'assigned',
            'at_pickup',
            'loaded',
            'in_transit',
            'in_progress',
            'at_dropoff',
          };
          final inTransit = orders.where((o) => onRoad.contains(o.status)).length;
          final done = orders.where((o) => o.status == 'delivered').length;
          final revenue = orders.fold<double>(0, (sum, o) => sum + (o.priceTotal ?? 0));
          final session = context.watch<SessionCubit>().state;
          final isClient = session is SessionActive && session.effectiveRole == UserRole.client;
          final visible = _visible(orders);

          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<OrdersCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1) هيدر العميل بهوية البراند، أو الهيدر المصوّر للأدمن والسواق
                      if (isClient) ...[
                        ClientBrandHeader(
                          title: l10n.orders,
                          subtitleWidget: ClientGreeting(
                            fallback: l10n.greeting,
                            style: Tokens.caption.copyWith(color: const Color(0xFFB9C7DA)),
                          ),
                          action: GlassIconAction(
                            icon: Icons.notifications_none_rounded,
                            tooltip: 'الإشعارات',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
                            decoration: BoxDecoration(
                              color: Tokens.surface,
                              borderRadius: BorderRadius.circular(Tokens.rLg),
                              border: Border.all(color: Tokens.line),
                              boxShadow: const [BoxShadow(color: Color(0x0A0E1B2C), blurRadius: 12, offset: Offset(0, 5))],
                            ),
                            child: Row(
                              children: [
                                Expanded(child: _Stat(value: '$active', label: l10n.shipmentUnit, icon: Icons.inventory_2_outlined)),
                                const _StatDivider(),
                                Expanded(child: _Stat(value: '$inTransit', label: l10n.inTransit, icon: Icons.local_shipping_outlined)),
                                const _StatDivider(),
                                Expanded(child: _Stat(value: '$done', label: l10n.delivered, icon: Icons.check_circle_outline)),
                              ],
                            ),
                          ),
                        ),
                      ] else
                      SizedBox(
                        height: 236,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              ZcImages.terminalBay,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const ColoredBox(color: Tokens.darkCanvas),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xE60F1117), Color(0x730F1117), Color(0xF70F1117)],
                                  stops: [0, 0.45, 1],
                                ),
                              ),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              ClientGreeting(
                                                fallback: l10n.greeting,
                                                style: Tokens.caption.copyWith(color: Colors.white70),
                                              ),
                                              Text(l10n.orders,
                                                  style: Tokens.h1.copyWith(color: Colors.white)),
                                            ],
                                          ),
                                        ),
                                        const ZcIconTile(
                                          icon: Icons.notifications_none_rounded,
                                          tone: IconTone.brand,
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('$active',
                                            style: Tokens.display.copyWith(color: Colors.white)),
                                        const SizedBox(width: Tokens.s2),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: Text(l10n.shipmentUnit,
                                              style: Tokens.caption.copyWith(color: Colors.white70)),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: Tokens.s3, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.16),
                                            borderRadius: BorderRadius.circular(Tokens.rPill),
                                          ),
                                          child: Text(
                                            '${inTransit.toString()} في الطريق',
                                            style: Tokens.caption.copyWith(color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: Tokens.s3),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: Tokens.s3, vertical: Tokens.s2),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(Tokens.rMd),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: _HeroFigure(
                                              value: '$inTransit',
                                              label: l10n.inTransit,
                                              icon: Icons.local_shipping_outlined,
                                            ),
                                          ),
                                          _HeroDivider(),
                                          Expanded(
                                            child: _HeroFigure(
                                              value: '$done',
                                              label: l10n.delivered,
                                              icon: Icons.check_circle_outline,
                                            ),
                                          ),
                                          _HeroDivider(),
                                          Expanded(
                                            child: _HeroFigure(
                                              value: revenue.toStringAsFixed(0),
                                              label: 'جنيه محصّل',
                                              icon: Icons.payments_outlined,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2) أدوات حقيقية: بحث، شرائح حالة، ترتيب، كثافة
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _search,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  hintText: 'ابحث برقم الطلب أو العميل',
                                  prefixIcon: const Icon(Icons.search, size: 20),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(vertical: Tokens.s3),
                                ),
                              ),
                            ),
                            const SizedBox(width: Tokens.s2),
                            _ToolButton(
                              icon: Icons.swap_vert,
                              tooltip: 'ترتيب',
                              onTap: () => setState(() =>
                                  _sort = _sort == _Sort.newest ? _Sort.amount : _Sort.newest),
                              active: _sort == _Sort.amount,
                            ),
                            if (!isClient) ...[
                              const SizedBox(width: Tokens.s2),
                              _ToolButton(
                                icon: _compact ? Icons.view_agenda_outlined : Icons.view_headline_outlined,
                                tooltip: 'كثافة العرض',
                                onTap: () => setState(() => _compact = !_compact),
                                active: _compact,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: Tokens.s3),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                        child: Row(
                          children: [
                            _Chip(
                              label: 'الكل',
                              selected: _filter == _StatusFilter.all,
                              onTap: () => setState(() => _filter = _StatusFilter.all),
                            ),
                            const SizedBox(width: Tokens.s2),
                            _Chip(
                              label: 'جاري',
                              selected: _filter == _StatusFilter.active,
                              onTap: () => setState(() => _filter = _StatusFilter.active),
                            ),
                            const SizedBox(width: Tokens.s2),
                            _Chip(
                              label: 'مسلَّم',
                              selected: _filter == _StatusFilter.delivered,
                              onTap: () => setState(() => _filter = _StatusFilter.delivered),
                            ),
                            const Spacer(),
                            Text(
                              '${visible.length} طلب',
                              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Tokens.s3),

                      if (state.loading && orders.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (!state.loading && state.error != null && orders.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: ZcStateStrip(
                            title: l10n.errorGeneric,
                            message: state.error!.message,
                            icon: Icons.cloud_off_rounded,
                            tone: IconTone.danger,
                            actionLabel: l10n.retry,
                            onAction: () => context.read<OrdersCubit>().refresh(),
                          ),
                        ),
                      if (!state.loading && state.error == null && orders.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: _OrdersEmpty(),
                        ),
                      if (orders.isNotEmpty && visible.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: ZcStateStrip(
                            title: 'لا يوجد طلب مطابق',
                            message: 'جرّب كلمة بحث أخرى أو أزل التصفية.',
                            icon: Icons.filter_alt_off_outlined,
                            tone: IconTone.neutral,
                            actionLabel: 'إزالة',
                            onAction: () => setState(() {
                              _search.clear();
                              _filter = _StatusFilter.all;
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Tokens.s3),
                    itemBuilder: (context, index) => OrderCard(
                      order: visible[index],
                      compact: _compact,
                      imageIndex: index,
                    ),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Tokens.brand),
        const SizedBox(height: 4),
        Text(value, style: Tokens.h3.copyWith(fontWeight: FontWeight.w800, color: Tokens.ink)),
        Text(label, style: Tokens.overline.copyWith(color: Tokens.inkSoft), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) => Container(width: 1, height: 34, color: Tokens.line);
}

class _HeroFigure extends StatelessWidget {
  const _HeroFigure({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: Colors.white70),
        const SizedBox(height: 2),
        Text(value, style: Tokens.h3.copyWith(color: Colors.white)),
        Text(label, style: Tokens.overline.copyWith(color: Colors.white70)),
      ],
    );
  }
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.18));
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.active,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active ? Tokens.brandSoft : Tokens.surface,
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: active ? Tokens.brand : Tokens.line),
          ),
          child: Icon(icon, size: 20, color: active ? Tokens.brandDeep : Tokens.inkSoft),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Tokens.brand : Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rPill),
          border: Border.all(color: selected ? Tokens.brand : Tokens.line),
        ),
        child: Text(
          label,
          style: Tokens.caption.copyWith(
            color: selected ? Colors.white : Tokens.ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _OrdersEmpty extends StatelessWidget {
  const _OrdersEmpty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(Tokens.s5),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Row(
        children: [
          const ZcIconTile(icon: Icons.inventory_2_outlined, tone: IconTone.brand, size: 48),
          const SizedBox(width: Tokens.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.noOrders, style: Tokens.h3),
                const SizedBox(height: 2),
                Text(l10n.noOrdersHint, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, this.compact = false, this.imageIndex = 0, super.key});

  final Order order;
  final bool compact;
  final int imageIndex;

  static const _images = [
    ZcImages.reachStacker,
    ZcImages.warehouseRacks,
    ZcImages.suezCanal,
    ZcImages.terminalBay,
  ];

  @override
  Widget build(BuildContext context) {
    final image = _images[imageIndex % _images.length];
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => OrderDetailPage(orderId: order.id, initial: order)),
        ),
        child: Container(
          padding: const EdgeInsets.all(Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(color: Tokens.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Tokens.rMd),
                child: SizedBox(
                  width: 64,
                  height: compact ? 64 : 92,
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Tokens.surfaceMuted,
                      child: Icon(Icons.local_shipping_outlined, color: Tokens.inkFaint),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: Tokens.s2),
                        StatusBadge(status: order.status),
                      ],
                    ),
                    const SizedBox(height: Tokens.s2),
                    RouteLine(
                      pickup: order.pickupAddress ?? '—',
                      dropoff: order.dropoffAddress ?? '—',
                      compact: true,
                    ),
                    if (!compact) ...[
                      const SizedBox(height: Tokens.s2),
                      Text(
                        order.cargoDescription ?? '—',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: Tokens.s2),
                    Row(
                      children: [
                        Icon(Icons.scale_outlined, size: 14, color: Tokens.inkFaint),
                        const SizedBox(width: 4),
                        Text(
                          order.weightKg == null
                              ? '—'
                              : '${order.weightKg!.toStringAsFixed(0)} كجم',
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        ),
                        if (order.createdAt != null) ...[
                          const SizedBox(width: Tokens.s3),
                          Icon(Icons.schedule, size: 14, color: Tokens.inkFaint),
                          const SizedBox(width: 4),
                          Text(
                            _shortDate(order.createdAt!),
                            style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                          ),
                        ],
                        const Spacer(),
                        if (order.priceTotal != null)
                          MoneyText(
                            amount: order.priceTotal!,
                            style: Tokens.h3,
                            color: Tokens.brandDeep,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _shortDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}
