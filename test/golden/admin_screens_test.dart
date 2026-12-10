import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zcargo_app/core/theme/app_theme.dart';
import '../support/admin_demo.dart';
import 'package:zcargo_app/features/admin/view/admin_customers_page.dart';
import 'package:zcargo_app/features/admin/view/admin_dashboard_page.dart';
import 'package:zcargo_app/features/admin/view/admin_fleet_page.dart';
import 'package:zcargo_app/features/admin/view/admin_intl_pricing_page.dart';
import 'package:zcargo_app/features/admin/view/admin_money_page.dart';
import 'package:zcargo_app/features/admin/view/admin_order_sheet.dart';
import 'package:zcargo_app/features/admin/view/admin_more_page.dart';
import 'package:zcargo_app/features/admin/view/admin_orders_page.dart';
import 'package:zcargo_app/features/admin/view/admin_broadcasts_page.dart';
import 'package:zcargo_app/features/admin/view/admin_shell.dart';
import 'package:zcargo_app/features/admin/view/admin_scope.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';

const String _fontFamily = 'Cairo';
const String _fontAsset = 'assets/fonts/Cairo-Variable.ttf';
const String _iconPath =
    '/tmp/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

Future<void> _loadFonts() async {
  final cairo = await rootBundle.load(_fontAsset);
  final loader = FontLoader(_fontFamily)..addFont(Future<ByteData>.value(cairo));
  await loader.load();

  final icons = File(_iconPath);
  if (!icons.existsSync()) return;
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(
      ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
    ));
  await iconLoader.load();
}

Widget _app(Widget home) {
  return AdminScope(
    repository: DemoAdminRepository(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    ),
  );
}

void _sizePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('admin dashboard', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(AdminDashboardPage(today: DateTime(2026, 12, 4))));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_01_dashboard.png'),
    );
  });

  testWidgets('admin shell navigation', (tester) async {
    _sizePhone(tester);
    // تاريخ ثابت: اللوحة بتكتب تاريخ النهارده، ولو سبناه على الساعة الجولدن
    // بيفشل كل يوم جديد من غير أي كود اتغير.
    await tester.pumpWidget(_app(AdminShell(today: DateTime(2026, 12, 9))));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_00_shell.png'),
    );
  });

  testWidgets('admin more tab', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminMorePage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_07_more.png'),
    );
  });

  testWidgets('admin orders', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminOrdersPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_02_orders.png'),
    );
  });

  testWidgets('admin fleet trucks', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminFleetPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_03_fleet_trucks.png'),
    );
  });

  testWidgets('admin fleet truck classes', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminFleetPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فئات الشاحنات'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_04_fleet_classes.png'),
    );
  });

  testWidgets('admin customers', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminCustomersPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_05_customers.png'),
    );
  });

  testWidgets('admin money', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminMoneyPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_06_money.png'),
    );
  });

  testWidgets('admin intl pricing', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AdminIntlPricingPage()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_08_intl_pricing.png'),
    );
  });

  testWidgets('admin custom notification', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(AdminBroadcastsPage(repository: DemoAdminRepository())));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'صيانة الجمعة');
    await tester.enterText(find.byType(TextField).at(1), 'الشحن هيقف الجمعة من 8 لـ10 الصبح للصيانة، والطلبات اللي عليها مواعيد هنأجلها.');
    await tester.pumpAndSettle();
    // معاينة العدد: لازم تشوف كم عميل هيوصله قبل الإرسال.
    await tester.tap(find.text('معاينة العدد'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_10_custom_notification.png'),
    );
  });

  testWidgets('admin postpone reason', (tester) async {
    _sizePhone(tester);
    final order = AdminDemoData.orders().first;
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => showAdminOrderSheet(context, order),
              child: const Text('افتح'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('تأجيل الشحنة'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأجيل الشحنة'));
    await tester.pumpAndSettle();
    // منتقي التاريخ والوقت بتوع النظام، وبعدهم دايلوج السبب بتاعنا.
    Finder dialogOk() => find
        .descendant(of: find.byType(Dialog), matching: find.byType(TextButton))
        .last;
    await tester.tap(dialogOk());
    await tester.pumpAndSettle();
    await tester.tap(dialogOk());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'السواق مش متاح بكرة الصبح',
    );
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_11_postpone_reason.png'),
    );
  });

  testWidgets('admin order sheet with driver suggestion', (tester) async {
    _sizePhone(tester);
    final order = AdminDemoData.orders().first;
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => showAdminOrderSheet(context, order),
              child: const Text('افتح'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    // ننزل لكارت الاقتراح وزرار الاعتماد
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/admin_09_order_suggestion.png'),
    );
  });
}
