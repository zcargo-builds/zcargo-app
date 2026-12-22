import '../auth/user_role.dart';

/// هويات الصفحات في التطبيق.
enum PageIdentity {
  home,
  orders,
  orderDetails,
  tracking,
  driverTrips,
  cod,
  wallet,
  dispatcherBoard,
  adminDashboard,
  profile,
}

/// سياسة التنقل: كل دور يرى تبويبات محددة، وكل صفحة لها أدوار مسموحة.
class NavigationPolicy {
  const NavigationPolicy._();

  /// حساب مسجّل لكن مش مربوط بشركة: كل مسارات الأعمال بترجع 403 no_company،
  /// فالشاشة الصح رسالة واضحة بدل لوحة فاضية. الأدمن العام مستثنى.
  static bool needsCompanyLink(UserRole role, String? companyId) =>
      role != UserRole.platformAdmin && (companyId == null || companyId.isEmpty);

  static const Map<UserRole, List<PageIdentity>> _tabs = {
    UserRole.client: [PageIdentity.home, PageIdentity.orders, PageIdentity.tracking, PageIdentity.profile],
    // Wallet tab hidden until the feature ships (App Store 2.1 — no “coming soon”).
    UserRole.companyAdmin: [
      PageIdentity.orders,
      PageIdentity.cod,
      PageIdentity.profile,
    ],
    UserRole.driver: [PageIdentity.driverTrips, PageIdentity.profile],
    UserRole.dispatcher: [
      PageIdentity.dispatcherBoard,
      PageIdentity.orders,
      PageIdentity.profile,
    ],
    UserRole.platformAdmin: [
      PageIdentity.adminDashboard,
      PageIdentity.orders,
      PageIdentity.profile,
    ],
  };

  static const Map<PageIdentity, Set<UserRole>> _allowed = {
    PageIdentity.home: {UserRole.client},
    PageIdentity.orders: {
      UserRole.client,
      UserRole.companyAdmin,
      UserRole.dispatcher,
      UserRole.platformAdmin,
    },
    PageIdentity.orderDetails: {
      UserRole.client,
      UserRole.companyAdmin,
      UserRole.dispatcher,
      UserRole.platformAdmin,
    },
    PageIdentity.tracking: {
      UserRole.client,
      UserRole.companyAdmin,
      UserRole.dispatcher,
      UserRole.platformAdmin,
    },
    PageIdentity.driverTrips: {UserRole.driver, UserRole.platformAdmin},
    PageIdentity.cod: {UserRole.driver, UserRole.client, UserRole.companyAdmin, UserRole.platformAdmin},
    PageIdentity.wallet: {UserRole.client, UserRole.companyAdmin, UserRole.platformAdmin},
    PageIdentity.dispatcherBoard: {UserRole.dispatcher, UserRole.platformAdmin},
    PageIdentity.adminDashboard: {UserRole.platformAdmin},
    PageIdentity.profile: {
      UserRole.client,
      UserRole.driver,
      UserRole.dispatcher,
      UserRole.companyAdmin,
      UserRole.platformAdmin,
    },
  };

  static List<PageIdentity> tabsFor(UserRole role) => _tabs[role] ?? const [PageIdentity.profile];

  static bool canAccess(UserRole role, PageIdentity page) =>
      (_allowed[page] ?? const <UserRole>{}).contains(role);

  /// الصفحة الأولى بعد الدخول.
  static PageIdentity homeFor(UserRole role) => tabsFor(role).first;
}
