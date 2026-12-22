import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/navigation/navigation_policy.dart';

void main() {
  group('NavigationPolicy', () {
    test('client lands on the home page and cannot see admin pages', () {
      expect(NavigationPolicy.homeFor(UserRole.client), PageIdentity.home);
      expect(NavigationPolicy.canAccess(UserRole.client, PageIdentity.home), isTrue);
      expect(NavigationPolicy.canAccess(UserRole.client, PageIdentity.orders), isTrue);
      expect(NavigationPolicy.canAccess(UserRole.client, PageIdentity.adminDashboard), isFalse);
    });

    test('driver only sees trips', () {
      expect(NavigationPolicy.tabsFor(UserRole.driver).first, PageIdentity.driverTrips);
      expect(NavigationPolicy.canAccess(UserRole.driver, PageIdentity.wallet), isFalse);
    });

    test('platform admin reaches the dashboard', () {
      expect(NavigationPolicy.homeFor(UserRole.platformAdmin), PageIdentity.adminDashboard);
      expect(NavigationPolicy.canAccess(UserRole.platformAdmin, PageIdentity.tracking), isTrue);
    });
  });

  group('UserRole.upgradeWith', () {
    test('dispatch permission promotes a client to dispatcher', () {
      expect(UserRole.client.upgradeWith({'dispatch.write'}), UserRole.dispatcher);
    });

    test('finance permission promotes a client to company admin', () {
      expect(UserRole.client.upgradeWith({'finance.write'}), UserRole.companyAdmin);
    });

    test('no permissions keeps the base role', () {
      expect(UserRole.driver.upgradeWith(const <String>{}), UserRole.driver);
    });

    test('real backend codes promote a client the same way', () {
      // company_admin role: finance.read + drivers.manage
      expect(UserRole.client.upgradeWith({'finance.read', 'drivers.manage', 'orders.assign'}), UserRole.companyAdmin);
      // dispatcher role: orders.assign + trips.update only
      expect(UserRole.client.upgradeWith({'orders.assign', 'trips.update', 'fleet.read'}), UserRole.dispatcher);
      // company_owner extras
      expect(UserRole.client.upgradeWith({'pricing.manage'}), UserRole.companyAdmin);
      // صلاحيات العميل العادية (طلب، دفع، قراءة مالية لمحفظته) لا ترقّيه لمدير شركة
      expect(UserRole.client.upgradeWith({'orders.create', 'payments.create'}), UserRole.client);
      expect(UserRole.client.upgradeWith({'finance.read', 'orders.read'}), UserRole.client);
      expect(UserRole.client.upgradeWith({'orders.read', 'tracking.read'}), UserRole.client);
    });

    test('a driver is never promoted out of the driver screens', () {
      // driver role carries trips.update in the backend
      expect(UserRole.driver.upgradeWith({'trips.update', 'orders.read'}), UserRole.driver);
    });

    test('company admin tabs include the COD collections screen', () {
      expect(NavigationPolicy.tabsFor(UserRole.companyAdmin), contains(PageIdentity.cod));
      expect(NavigationPolicy.canAccess(UserRole.companyAdmin, PageIdentity.cod), isTrue);
    });

    test('company admin tabs do not include the unfinished wallet screen', () {
      expect(NavigationPolicy.tabsFor(UserRole.companyAdmin), isNot(contains(PageIdentity.wallet)));
    });
  });
}
