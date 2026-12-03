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
  });
}
