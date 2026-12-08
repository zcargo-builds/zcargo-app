import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/user_role.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/admin_repository.dart';
import 'admin_access_denied.dart';
import 'admin_customers_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_fleet_page.dart';
import 'admin_money_page.dart';
import 'admin_more_page.dart';
import 'admin_orders_page.dart';
import 'admin_scope.dart';

/// نقطة الدخول لسطح الأدمن. تُركَّب من الغلاف الرئيسي بدلًا من صفحة
/// `adminDashboard` الفارغة، أو تُفتح مباشرة في اختبار/عرض.
///
/// بلا `repository` تُبنى على `ApiClient` الحقيقي المسجَّل في `core/di/locator.dart`.
class AdminSurface extends StatelessWidget {
  const AdminSurface({this.repository, super.key});

  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, session) {
        final role = session is SessionActive ? session.effectiveRole : null;
        // الحارس: الدور من الـAPI فقط. لا مفتاح محلي ولا شاشة تجريبية تفتح السطح.
        if (role != UserRole.platformAdmin) {
          return AdminAccessDenied(roleLabel: role?.labelAr);
        }
        final resolved = repository ?? ApiAdminRepository(locator<ApiClient>());
        return AdminScope(repository: resolved, child: const AdminShell());
      },
    );
  }
}

/// سطح الأدمن: أربعة تبويبات للعمل اليومي، وتبويب "المزيد" للعمليات
/// والإعدادات. أي شاشة لا تُفتح كل يوم لا تاخد تبويبًا في الشريط السفلي.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key, this.today});

  /// تاريخ رأس اللوحة؛ بيتثبت في الاختبارات عشان الصورة المرجعية ماتتغيرش كل يوم.
  final DateTime? today;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  void _openMoney() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminScope(
          repository: AdminScope.of(context),
          child: const AdminMoneyPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: IndexedStack(
        index: _index,
        children: [
          AdminDashboardPage(
            today: widget.today,
            onOpenOrders: () => _go(1),
            onOpenFleet: () => _go(2),
            onOpenCustomers: () => _go(3),
            onOpenMoney: _openMoney,
          ),
          const AdminOrdersPage(),
          const AdminFleetPage(),
          const AdminCustomersPage(),
          const AdminMorePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'اللوحة',
          ),
          NavigationDestination(
            icon: const Icon(Icons.list_alt_outlined),
            selectedIcon: const Icon(Icons.list_alt_rounded),
            label: l10n.adminOrders,
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping_rounded),
            label: 'الأسطول',
          ),
          NavigationDestination(
            icon: const Icon(Icons.business_outlined),
            selectedIcon: const Icon(Icons.business_rounded),
            label: l10n.adminCustomers,
          ),
          const NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}
