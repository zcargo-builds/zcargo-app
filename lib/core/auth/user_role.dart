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
  String get labelAr => switch (this) {
        UserRole.client => 'عميل شحن',
        UserRole.driver => 'سائق',
        UserRole.dispatcher => 'منسّق حركة',
        UserRole.companyAdmin => 'مدير شركة',
        UserRole.platformAdmin => 'أدمن المنصة',
      };

  /// ترقية الدور عندما يملك المستخدم صلاحية أعلى.
  UserRole upgradeWith(Set<String> permissions) {
    if (this == UserRole.platformAdmin) return this;
    if (permissions.contains('dispatch.write') || permissions.contains('trips.assign')) {
      return UserRole.dispatcher;
    }
    if (permissions.contains('finance.write') || permissions.contains('accounts.write')) {
      return UserRole.companyAdmin;
    }
    return this;
  }
}
