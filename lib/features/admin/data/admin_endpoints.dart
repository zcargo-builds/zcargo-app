/// مسارات الأدمن. مستقلة عن `core/api/endpoints.dart` حتى لا تتصادم مع
/// الشاشات الأخرى التي يبنيها غيري في نفس الريبو.
class AdminEndpoints {
  const AdminEndpoints._();

  static const String adminOrders = '/v1/admin/orders';
  static const String analyticsDaily = '/v1/analytics/daily';
  static const String analyticsFleet = '/v1/analytics/fleet';
  static const String analyticsDrivers = '/v1/analytics/drivers';
  static const String financeOverview = '/v1/finance/overview';
  static const String receivables = '/v1/finance/receivables';
  static const String truckTypes = '/v1/fleet/truck-types';
  static const String fleetDrivers = '/v1/fleet/drivers';
  static const String fleetTrucks = '/v1/fleet/trucks';
  static const String pricingRules = '/v1/pricing-rules';
  static const String pricingCompanies = '/v1/admin/pricing/companies';
  static const String accounts = '/v1/accounts';
  static const String cod = '/v1/cod';
  static const String documents = '/v1/uploads';
  static const String rbacRoles = '/v1/rbac/roles';
  static const String rbacProfiles = '/v1/rbac/profiles';
  static const String rbacGrants = '/v1/rbac/grants';
  static const String rbacRevoke = '/v1/rbac/grants/revoke';
  static const String supportTickets = '/v1/admin/support/tickets';
  static const String partnerApplications = '/v1/admin/partner-applications';

  static String tripAssign(String tripId) => '/v1/trips/$tripId/assign';
  static String tripOverride(String tripId) => '/v1/admin/trips/$tripId/override';
  static String driverStatus(String driverId) => '/v1/admin/drivers/$driverId/status';
  static String accountStatus(String accountId) => '/v1/admin/accounts/$accountId/status';
  static String codSettle(String id) => '/v1/cod/$id/settle';
  static String documentReview(String id) => '/v1/uploads/$id/review';
  static String partnerApprove(String id) => '/v1/admin/partner-applications/$id/approve';
  static String partnerReject(String id) => '/v1/admin/partner-applications/$id/reject';
  static String documentUrl(String id) => '/v1/uploads/$id/url';
  static String rbacGrantsOf(String profileId) => '/v1/rbac/grants/$profileId';
  static String supportTicketStatus(String id) => '/v1/admin/support/tickets/$id/status';
  static String pricingRulesFor(String companyId) => '/v1/pricing-rules?companyId=$companyId';

  // اقتراح السواق وبيانات قائمة النقل الدولي
  static String driverSuggestions(String orderId) => '/v1/admin/orders/$orderId/driver-suggestions';
  static String postponeOrder(String orderId) => '/v1/admin/orders/$orderId/postpone';
  static const String broadcasts = '/v1/admin/broadcasts';
  static const String broadcastPreview = '/v1/admin/broadcasts/preview';
  static const String intlTariffs = '/v1/intl-tariffs';
  static String intlTariff(String id) => '/v1/admin/intl-tariffs/$id';
  static const String currencyNotes = '/v1/admin/currency-notes';
  static String currencyNote(String code) => '/v1/admin/currency-notes/$code';
  static const String currencyRates = '/v1/admin/currency-rates';
  static String currencyRate(String code) => '/v1/admin/currency-rates/$code';
  static const String currencyRatesRefresh = '/v1/admin/currency-rates/refresh';
}
