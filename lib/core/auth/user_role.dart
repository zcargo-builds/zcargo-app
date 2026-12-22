/// الأدوار في التطبيق. الـAPI يفرّق بين admin/client/driver في التوكين،
/// والصلاحيات الدقيقة (منسّق، مدير شركة) تأتي من /v1/me/permissions.
enum UserRole {
  client,
  driver,
  dispatcher,
  companyAdmin,
  platformAdmin;

  static UserRole fromApi(String? apiRole) {
    switch (apiRole) {
      case 'admin':
        return UserRole.platformAdmin;
      case 'driver':
        return UserRole.driver;
      case 'client':
      default:
        return UserRole.client;
    }
  }

  /// الدور المعروض في الواجهة، مع ترقية الشاشات حسب الصلاحيات.
  String get labelAr => labelForLang('ar');

  String get labelEn => labelForLang('en');

  String labelForLang(String languageCode) => switch (this) {
        UserRole.client => languageCode == 'en' ? 'Shipper' : 'عميل شحن',
        UserRole.driver => languageCode == 'en' ? 'Driver' : 'سائق',
        UserRole.dispatcher => languageCode == 'en' ? 'Dispatcher' : 'منسّق حركة',
        UserRole.companyAdmin => languageCode == 'en' ? 'Company admin' : 'مدير شركة',
        UserRole.platformAdmin => languageCode == 'en' ? 'Platform admin' : 'أدمن المنصة',
      };

  /// أكواد صلاحيات الباك إند اللي بتفرّق مدير الشركة عن المنسّق.
  /// (الأكواد القديمة dispatch.write/finance.write/accounts.write كانت مش موجودة
  /// في كتالوج الصلاحيات أصلاً، فالترقية ما كانتش بتحصل مع الـAPI الحقيقي.)
  /// صلاحيات إدارة فقط. `finance.read` و`payments.create` ممنوعان هنا: العميل العادي
  /// يملكهما لمحفظته ودفعه، فكانا يرقّونه لمدير شركة ويخفون تبويب الرئيسية.
  static const Set<String> companyAdminSignals = {
    'drivers.manage',
    'fleet.manage',
    'pricing.manage',
    'payments.capture',
  };

  static const Set<String> dispatcherSignals = {'orders.assign', 'trips.update'};

  /// ترقية الدور عندما يملك المستخدم صلاحية أعلى.
  UserRole upgradeWith(Set<String> permissions) {
    if (this == UserRole.platformAdmin || this == UserRole.driver) return this;
    if (permissions.any(companyAdminSignals.contains) ||
        permissions.contains('finance.write') ||
        permissions.contains('accounts.write')) {
      return UserRole.companyAdmin;
    }
    if (permissions.any(dispatcherSignals.contains) ||
        permissions.contains('dispatch.write') ||
        permissions.contains('trips.assign')) {
      return UserRole.dispatcher;
    }
    return this;
  }
}
