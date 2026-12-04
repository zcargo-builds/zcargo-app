import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/images.dart';
import '../../../core/brand/logo_mark.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../wallet/view/wallet_page.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';
import 'addresses_page.dart';
import 'create_order_page.dart';
import 'notifications_page.dart';
import 'support_page.dart';

/// الصفحة الرئيسية للعميل: هيدر بهوية زد كارجو، بانر، الخدمات، ونداء طلب شحنة.
class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final name = session is SessionActive ? (session.email?.split('@').first ?? '') : '';
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(name: name),
            const Padding(
              padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
              child: _HeroBanner(),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s5, Tokens.s4, 0),
              child: _ServicesGrid(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
              child: _InternationalTile(
                onTap: () => _openOrder(context, international: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s5, Tokens.s4, 0),
              child: SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: () => _openOrder(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: Tokens.brand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rLg)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.arrow_back, size: 20),
                      SizedBox(width: Tokens.s2),
                      Text('لطلب شحنة الآن', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s6),
              child: _QuickLinks(),
            ),
          ],
        ),
      ),
    );
  }

  static void _openOrder(
    BuildContext context, {
    bool international = false,
    String? truckTypeCode,
    String? cargoHint,
  }) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CreateOrderPage(
        international: international,
        truckTypeCode: truckTypeCode,
        cargoHint: cargoHint,
      ),
    ));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Tokens.surface,
      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3),
      child: Row(
        children: [
          const ZcLogoMark(size: 40, background: Tokens.brand, radiusFactor: Tokens.rMd / 40),
          const SizedBox(width: Tokens.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ZCargo', style: Tokens.h2),
                Text(
                  name.isEmpty ? 'نقل ثقيل · تتبع مباشر' : 'أهلاً $name',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const _BellButton(),
        ],
      ),
    );
  }
}

/// جرس الإشعارات مع شارة عدد غير المقروء — الرقم من الخادم، ولا شارة لو مفيش جديد.
class _BellButton extends StatefulWidget {
  const _BellButton();

  @override
  State<_BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<_BellButton> {
  late Future<int> _unread = _load();

  Future<int> _load() async {
    final result = await locator<ClientRepository>().notifications();
    final list = result.valueOrNull ?? const <AppNotification>[];
    return list.where((n) => n.unread).length;
  }

  Future<void> _open() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
    );
    if (!mounted) return;
    setState(() => _unread = _load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: _open,
              icon: const Icon(Icons.notifications_none_rounded),
              tooltip: 'الإشعارات',
            ),
            if (count > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Tokens.brand,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    count > 9 ? '٩+' : '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: SizedBox(
        height: 168,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              ZcImages.heroTerminal,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(color: Tokens.darkCanvas),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xE60F1117), Color(0x660F1117)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Tokens.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('خدمات نقل وشحن البضائع',
                      style: Tokens.h2.copyWith(color: Colors.white, height: 1.3)),
                  const SizedBox(height: Tokens.s1),
                  Text(
                    'داخل مصر وخارجها — أسطول فئات متعددة وتتبع لحظي.',
                    style: Tokens.caption.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  static const List<({IconData icon, String title, String? truck, String? cargo})> _services = [
    (icon: Icons.restaurant_outlined, title: 'توصيل للمطاعم', truck: 'quarter', cargo: 'توصيل طلبات مطاعم'),
    (icon: Icons.inventory_2_outlined, title: 'نقل بضائع', truck: null, cargo: 'بضائع'),
    (icon: Icons.local_shipping_outlined, title: 'شحن طرد', truck: 'quarter', cargo: 'طرود'),
    (icon: Icons.alt_route_outlined, title: 'شحن بين المحافظات', truck: null, cargo: 'شحنة بين محافظات'),
    (icon: Icons.chair_outlined, title: 'نقل أثاث ومعدات', truck: 'truck_5t', cargo: 'أثاث ومعدات'),
    (icon: Icons.storefront_outlined, title: 'توصيل للسوبر ماركت', truck: 'quarter', cargo: 'بقالة وسوبر ماركت'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الخدمات', style: Tokens.h3),
        const SizedBox(height: Tokens.s2),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Tokens.s2,
          crossAxisSpacing: Tokens.s2,
          childAspectRatio: 0.95,
          children: _services
              .map((s) => _ServiceTile(
                    icon: s.icon,
                    title: s.title,
                    onTap: () => ClientHomePage._openOrder(
                      context,
                      truckTypeCode: s.truck,
                      cargoHint: s.cargo,
                    ),
                  ))
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Tokens.s2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: Tokens.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZcIconTile(icon: icon, tone: IconTone.brand, size: 40, iconSize: 20),
              const SizedBox(height: Tokens.s2),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: Tokens.caption.copyWith(color: Tokens.ink, fontWeight: FontWeight.w600, height: 1.25),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InternationalTile extends StatelessWidget {
  const _InternationalTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: Tokens.line),
          ),
          child: Row(
            children: [
              const ZcIconTile(icon: Icons.public, tone: IconTone.brand, size: 44),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('شحن دولي', style: Tokens.h3),
                    Text('من وإلى مصر — إنكوترمز ومدة متوقعة',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: Tokens.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

/// المحفظة والعناوين والدعم: المحفظة خرجت من شريط التبويبات حسب الموكاب، فمدخلها هنا.
class _QuickLinks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final links = <({IconData icon, String title, Widget page})>[
      (icon: Icons.account_balance_wallet_outlined, title: 'المحفظة', page: const WalletPage()),
      (icon: Icons.place_outlined, title: 'العناوين', page: const AddressesPage()),
      (icon: Icons.support_agent_outlined, title: 'الدعم', page: const SupportPage()),
    ];
    return Row(
      children: links
          .map((l) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: Tokens.surface,
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Tokens.rMd),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => l.page)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Tokens.rMd),
                          border: Border.all(color: Tokens.line),
                        ),
                        child: Column(
                          children: [
                            Icon(l.icon, size: 20, color: Tokens.brand),
                            const SizedBox(height: 6),
                            Text(l.title, style: Tokens.caption.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ))
          .toList(growable: false),
    );
  }
}
