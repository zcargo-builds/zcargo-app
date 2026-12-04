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
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: tabs.map(_destinationFor).toList(growable: false),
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
        PageIdentity.tracking => const ClientTrackingTab(),
        PageIdentity.orderDetails => const SizedBox.shrink(),
      };

  NavigationDestination _destinationFor(PageIdentity page) {
    final l10n = AppLocalizations.of(context);
    return switch (page) {
      PageIdentity.home => const NavigationDestination(
          icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
      PageIdentity.orders => NavigationDestination(
          icon: const Icon(Icons.list_alt_outlined), label: l10n.orders),
      PageIdentity.wallet => NavigationDestination(
          icon: const Icon(Icons.account_balance_wallet_outlined), label: l10n.wallet),
      PageIdentity.profile => NavigationDestination(
          icon: const Icon(Icons.person_outline), label: l10n.profile),
      PageIdentity.driverTrips => NavigationDestination(
          icon: const Icon(Icons.local_shipping_outlined), label: l10n.driverTrips),
      PageIdentity.cod => NavigationDestination(
          icon: const Icon(Icons.payments_outlined), label: l10n.cod),
      PageIdentity.dispatcherBoard => NavigationDestination(
          icon: const Icon(Icons.dashboard_outlined), label: l10n.dispatcherBoard),
      PageIdentity.adminDashboard => NavigationDestination(
          icon: const Icon(Icons.insights_outlined), label: l10n.adminDashboard),
      PageIdentity.tracking => const NavigationDestination(
          icon: Icon(Icons.map_outlined), label: 'تتبع الشحنة'),
      PageIdentity.orderDetails => NavigationDestination(
          icon: const Icon(Icons.arrow_forward), label: ''),
    };
  }
}

/// الدور الافتراضي قبل تحميل الجلسة (شاشة الدخول تظهر بدلًا منه).
class UserRoleFallback {
  const UserRoleFallback._();
  static const role = UserRole.client;
}
