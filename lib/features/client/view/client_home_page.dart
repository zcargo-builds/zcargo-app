import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../orders/view/orders_page.dart';
import '../../wallet/view/wallet_page.dart';
import 'addresses_page.dart';
import 'create_order_page.dart';
import 'notifications_page.dart';
import 'support_page.dart';

/// الصفحة الرئيسية للعميل: الخدمات في مكان واحد.
class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final name = session is SessionActive ? (session.email?.split('@').first ?? '') : '';
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Tokens.s4),
          children: [
            Text('أهلاً${name.isEmpty ? '' : ' $name'}', style: Tokens.h1),
            const SizedBox(height: 4),
            Text('شحن داخل مصر وخارجها، وتتبع لحظي لشحناتك.',
                style: Tokens.body.copyWith(color: Tokens.inkSoft)),
            const SizedBox(height: Tokens.s5),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: Tokens.s3,
              crossAxisSpacing: Tokens.s3,
              childAspectRatio: 1.15,
              children: [
                _ServiceCard(
                  icon: Icons.add_box_outlined,
                  title: 'طلب شحن جديد',
                  subtitle: 'تسعير فوري حسب المسار والحمولة',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const CreateOrderPage())),
                ),
                _ServiceCard(
                  icon: Icons.list_alt_outlined,
                  title: 'طلباتي',
                  subtitle: 'كل الشحنات وحالتها',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const OrdersPage())),
                ),
                _ServiceCard(
                  icon: Icons.place_outlined,
                  title: 'العناوين',
                  subtitle: 'عناوين محفوظة للاستلام والتسليم',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const AddressesPage())),
                ),
                _ServiceCard(
                  icon: Icons.notifications_none_rounded,
                  title: 'الإشعارات',
                  subtitle: 'تحديثات الشحنات والتنبيهات',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const NotificationsPage())),
                ),
                _ServiceCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'المحفظة',
                  subtitle: 'الرصيد والمصروفات',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const WalletPage())),
                ),
                _ServiceCard(
                  icon: Icons.support_agent_outlined,
                  title: 'الدعم',
                  subtitle: 'تواصل مع فريق زد كارجو',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const SupportPage())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZcIconTile(icon: icon, tone: IconTone.brand, size: 40, iconSize: 20),
              const Spacer(),
              Text(title, style: Tokens.h3),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
