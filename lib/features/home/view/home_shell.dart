import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/user_role.dart';
import '../../../core/navigation/navigation_policy.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/view/admin_shell.dart';
import '../../cod/view/cod_page.dart';
import '../../driver/view/driver_trips_page.dart';
import '../../client/view/client_home_page.dart';
import '../../client/view/client_tracking_tab.dart';
import 'client_tab_bar.dart';
import '../../orders/view/orders_page.dart';
import '../../profile/view/profile_page.dart';
import '../../wallet/view/wallet_page.dart';

/// الغلاف الرئيسي: التبويبات تتغير حسب دور المستخدم وصلاحياته.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final role = session is SessionActive
        ? session.effectiveRole
        : UserRoleFallback.role;
    // الأدمن له شريطه الخاص بستة تبويبات (يشمل حسابي)، فلا نكرر الشريط.
    if (role == UserRole.platformAdmin) return const AdminSurface();
    final tabs = NavigationPolicy.tabsFor(role);
    final safeIndex = _index.clamp(0, tabs.length - 1);
    // العميل له شريط كحلي بكبسولة برتقالية (هوية زد كارجو)، والباقي على الشريط القياسي.
    if (role == UserRole.client) {
      return Scaffold(
        body: IndexedStack(
          index: safeIndex,
          children: tabs.map(_pageFor).toList(growable: false),
        ),
        bottomNavigationBar: ClientTabBar(
          index: safeIndex,
          onSelected: (i) => setState(() => _index = i),
          items: const [
            (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'الرئيسية'),
            (icon: Icons.list_alt_outlined, activeIcon: Icons.list_alt_rounded, label: 'الطلبات'),
            (icon: Icons.map_outlined, activeIcon: Icons.map_rounded, label: 'تتبع الشحنة'),
            (icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'حسابي'),
          ],
        ),
      );
    }
    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: tabs.map(_pageFor).toList(growable: false),
      ),
      bottomNavigationBar: ClientTabBar(
        index: safeIndex,
        onSelected: (i) => setState(() => _index = i),
        items: tabs.map(_itemFor).toList(growable: false),
      ),
    );
  }

  Widget _pageFor(PageIdentity page) => switch (page) {
        PageIdentity.home => const ClientHomePage(),
        PageIdentity.orders || PageIdentity.dispatcherBoard => const OrdersPage(),
        PageIdentity.adminDashboard => const AdminSurface(),
        PageIdentity.driverTrips => const DriverTripsPage(),
        PageIdentity.profile => const ProfilePage(),
        PageIdentity.wallet => const WalletPage(),
        PageIdentity.cod => const CodPage(),
        PageIdentity.tracking => ClientTrackingTab(onCreateOrder: () => setState(() => _index = 0)),
        PageIdentity.orderDetails => const SizedBox.shrink(),
      };

  ({IconData icon, IconData activeIcon, String label}) _itemFor(PageIdentity page) {
    final l10n = AppLocalizations.of(context);
    return switch (page) {
      PageIdentity.home => (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.homeTab),
      PageIdentity.orders => (icon: Icons.list_alt_outlined, activeIcon: Icons.list_alt_rounded, label: l10n.orders),
      PageIdentity.wallet => (icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded, label: l10n.wallet),
      PageIdentity.profile => (icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: l10n.profile),
      PageIdentity.driverTrips => (icon: Icons.local_shipping_outlined, activeIcon: Icons.local_shipping_rounded, label: l10n.driverTrips),
      PageIdentity.cod => (icon: Icons.payments_outlined, activeIcon: Icons.payments_rounded, label: l10n.cod),
      PageIdentity.dispatcherBoard => (icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: l10n.dispatcherBoard),
      PageIdentity.adminDashboard => (icon: Icons.insights_outlined, activeIcon: Icons.insights_rounded, label: l10n.adminDashboard),
      PageIdentity.tracking => (icon: Icons.map_outlined, activeIcon: Icons.map_rounded, label: l10n.trackShipmentTab),
      PageIdentity.orderDetails => (icon: Icons.arrow_forward, activeIcon: Icons.arrow_forward, label: ''),
    };
  }
}

/// الدور الافتراضي قبل تحميل الجلسة (شاشة الدخول تظهر بدلًا منه).
class UserRoleFallback {
  const UserRoleFallback._();
  static const role = UserRole.client;
}
