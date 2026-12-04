import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/navigation/navigation_policy.dart';
import 'package:zcargo_app/features/auth/view/no_company_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:zcargo_app/l10n/app_localizations_ar.dart';

void main() {
  group('NavigationPolicy.needsCompanyLink', () {
    test('client بدون شركة محتاج ربط', () {
      expect(NavigationPolicy.needsCompanyLink(UserRole.client, null), isTrue);
      expect(NavigationPolicy.needsCompanyLink(UserRole.client, ''), isTrue);
    });

    test('client مربوط بشركة يفتح التطبيق عادي', () {
      expect(NavigationPolicy.needsCompanyLink(UserRole.client, 'c1'), isFalse);
    });

    test('السواق والمدير بلا شركة برضه محتاجين ربط', () {
      expect(NavigationPolicy.needsCompanyLink(UserRole.driver, null), isTrue);
      expect(NavigationPolicy.needsCompanyLink(UserRole.companyAdmin, null), isTrue);
    });

    test('الأدمن العام مستثنى لأنه بيشتغل عبر الشركات', () {
      expect(NavigationPolicy.needsCompanyLink(UserRole.platformAdmin, null), isFalse);
    });
  });

  testWidgets('شاشة "مش مربوط بشركة" بتعرض الإيميل والخطوة اللي بعدها', (tester) async {
    var signedOut = false;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NoCompanyPage(email: 'e2e.nocompany@zcargo.test', onSignOut: () => signedOut = true),
    ));
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsAr();
    expect(find.text(l10n.noCompanyTitle), findsOneWidget);
    expect(find.textContaining('e2e.nocompany@zcargo.test'), findsOneWidget);
    await tester.tap(find.text(l10n.logout));
    expect(signedOut, isTrue);
  });
}
