/// ثوابت المسارات — مطابقة لـsrc/http/routes.ts و routes.finance.ts و routes.wallet.ts
class Endpoints {
  const Endpoints._();

  static const String health = '/health';
  static const String mePermissions = '/v1/me/permissions';

  // التسجيل الذاتي: عميل يتفعّل فوراً، وسواق يدخل طابور موافقة الأدمن.
  static const String authRegister = '/v1/auth/register';
  static const String meRegistration = '/v1/me/registration';
  static const String partnerApplications = '/v1/admin/partner-applications';
  static String partnerApprove(String id) => '/v1/admin/partner-applications/$id/approve';
  static String partnerReject(String id) => '/v1/admin/partner-applications/$id/reject';

  static const String company = '/v1/company';
  static const String accounts = '/v1/accounts';
  static const String orders = '/v1/orders';
  static String order(String id) => '/v1/orders/$id';
  static String orderQuote(String id) => '/v1/orders/$id/quote';
  static String orderTrips(String id) => '/v1/orders/$id/trips';
  static String orderMatches(String id) => '/v1/orders/$id/matches';
  static String orderPii(String id) => '/v1/orders/$id/pii';
  static String orderRating(String id) => '/v1/orders/$id/rating';

  static const String driverTrips = '/v1/driver/trips';
  static String trip(String id) => '/v1/trips/$id';
  static String tripActions(String id) => '/v1/trips/$id/actions';
  static String tripAssign(String id) => '/v1/trips/$id/assign';
  static String tripTransition(String id) => '/v1/trips/$id/transition';
  static String tripEvents(String id) => '/v1/trips/$id/events';
  static String tripTracking(String id) => '/v1/trips/$id/tracking';
  static String tripRoute(String id) => '/v1/trips/$id/route';
  static String tripPositions(String id) => '/v1/trips/$id/positions';
  static String tripSettlementPreview(String id) => '/v1/trips/$id/settlement-preview';
  static String tripSettle(String id) => '/v1/trips/$id/settle';

  static const String truckTypes = '/v1/fleet/truck-types';
  static const String intlTariffs = '/v1/intl-tariffs';
  static const String trucks = '/v1/fleet/trucks';
  static const String drivers = '/v1/fleet/drivers';

  static String wallet(String accountId) => '/v1/wallets/$accountId';
  static String walletTransactions(String accountId) =>
      '/v1/wallets/$accountId/transactions';
  static String walletStatement(String accountId) => '/v1/wallets/$accountId/statement';
  static String walletTopup(String accountId) => '/v1/wallets/$accountId/topup';
  static String account(String id) => '/v1/accounts/$id';
  static String accountStatement(String id) => '/v1/accounts/$id/statement';

  static const String checkoutQuote = '/v1/checkout/quote';
  static const String checkout = '/v1/checkout';
  static String checkoutById(String id) => '/v1/checkout/$id';
  static String checkoutStart(String id) => '/v1/checkout/$id/start';
  static String checkoutConfirm(String id) => '/v1/checkout/$id/confirm';

  static const String cod = '/v1/cod';
  static const String codExposure = '/v1/cod/exposure';
  static String codById(String id) => '/v1/cod/$id';
  static String codPreview(String id) => '/v1/cod/$id/preview';
  static String codCollect(String id) => '/v1/cod/$id/collect';
  static String codMark(String id) => '/v1/cod/$id/mark';
  static String codSettle(String id) => '/v1/cod/$id/settle';

  static const String pricingQuote = '/v1/pricing/quote';
  static const String addresses = '/v1/addresses';
  static String address(String id) => '/v1/addresses/$id';
  static const String devices = '/v1/devices';
  static const String devicesUnregister = '/v1/devices/unregister';
  static const String notifications = '/v1/notifications';
  static const String notificationPreferences = '/v1/notification-preferences';
  static String notificationRead(String id) => '/v1/notifications/$id/read';
  static const String supportTickets = '/v1/support/tickets';
  static const String profile = '/v1/profile';
  /// حذف الحساب وبياناته المرتبطة — DELETE /v1/profile.
  static const String deleteAccount = profile;

  static const String analyticsSummary = '/v1/analytics/summary';
  static const String financeOverview = '/v1/finance/overview';
}
