import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/data/draft_store.dart';
import 'package:zcargo_app/features/client/flow/service_flow.dart';
import 'package:zcargo_app/features/client/model/client_models.dart';
import 'package:zcargo_app/features/client/view/address_form_page.dart';
import 'package:zcargo_app/features/client/view/service_order_page.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/core/geo/egypt_locations.dart';
import 'support/client_fakes.dart';

Future<(FakeClientRepo, FakeOrdersRepo, MemoryDraftStore)> _setup(WidgetTester tester, Widget page) async {
  final repo = FakeClientRepo();
  final orders = FakeOrdersRepo();
  final drafts = MemoryDraftStore();
  final g = GetIt.instance;
  await g.reset();
  g
    ..registerSingleton<ClientRepository>(repo)
    ..registerSingleton<OrdersRepository>(orders)
    ..registerSingleton<DraftStore>(drafts);
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    theme: AppTheme.light,
    builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: page,
  ));
  await tester.pumpAndSettle();
  return (repo, orders, drafts);
}

Future<void> _pickAddr(WidgetTester tester, String tileText, String label) async {
  await tester.tap(find.text(tileText));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  test('truck is chosen by load, not typed weight', () {
    final small = estimateFurniture({'bed_single': 1, 'box': 3});
    expect(pickTruck(fakeTrucks, small)!.code, 'quarter');
    final big = estimateFurniture({'bed_double': 6, 'corner': 2});
    expect(big.volumeM3, greaterThan(25));
    expect(pickTruck(fakeTrucks, big)!.code, 'truck_5t');
    expect(pickTruck(fakeTrucks, const LoadEstimate(weightKg: 99999, volumeM3: 1)), isNull);
    expect(pickTruck(fakeTrucks, small, cooling: true), isNull);
  });

  test('every governorate has areas with valid Egypt coordinates', () {
    expect(egyptGovernorates.length, 27);
    for (final g in egyptGovernorates) {
      expect(g.areas, isNotEmpty, reason: g.name);
      for (final a in g.areas) {
        expect(a.lat, inInclusiveRange(21.5, 32.0), reason: '${g.name}/${a.name}');
        expect(a.lng, inInclusiveRange(24.5, 37.0), reason: '${g.name}/${a.name}');
      }
    }
  });

  testWidgets('furniture flow: no weight field, truck auto-picked, order sent with estimated load', (tester) async {
    final (_, orders, _) = await _setup(tester, const ServiceOrderPage(kind: ServiceKind.furniture));
    expect(find.text('الوزن بالطن'), findsNothing);
    await _pickAddr(tester, 'من (الاستلام)', 'البيت');
    await _pickAddr(tester, 'إلى (التسليم)', 'المخزن');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('الوزن بالطن'), findsNothing);
    // لازم قطعة واحدة على الأقل
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ضيف قطعة أثاث واحدة على الأقل.'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('ضيف قطعة أثاث واحدة على الأقل.'), findsOneWidget);
    await tester.scrollUntilVisible(find.byTooltip('زوّد سرير مزدوج'), -300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('زوّد سرير مزدوج'));
    await tester.scrollUntilVisible(find.byTooltip('زوّد ثلاجة'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('زوّد ثلاجة'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('المركبة المناسبة'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('المركبة المناسبة: ربع نقل'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال الطلب وعرض السعر'));
    await tester.pumpAndSettle();
    expect(orders.last!['truck'], 't1');
    expect(orders.last!['plat'], 31.2);
    expect((orders.last!['w'] as double), closeTo((70 + 70) * 1.15, 0.1));
    // صفحة الحساب سطر بسطر
    expect(find.text('إزاي اتحسب السعر'), findsOneWidget);
    expect(find.textContaining('183'), findsWidgets);
    expect(find.textContaining('15 ج.م/كم'), findsOneWidget);
    expect(find.text('2995.46 ج.م'), findsOneWidget);
  });

  testWidgets('governorates flow rejects two addresses in the same governorate', (tester) async {
    final (repo, _, _) = await _setup(tester, const ServiceOrderPage(kind: ServiceKind.governorates));
    repo.list = [
      ...repo.list,
      const SavedAddress(id: 'a3', label: 'الفرع', address: 'الإسكندرية - العجمي - شارع 3', lat: 31.1, lng: 29.7),
    ];
    // إعادة فتح الصفحة بالعناوين الجديدة
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.light,
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const ServiceOrderPage(kind: ServiceKind.governorates),
    ));
    await tester.pumpAndSettle();
    await _pickAddr(tester, 'من (الاستلام)', 'البيت');
    await _pickAddr(tester, 'إلى (التسليم)', 'الفرع');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.textContaining('محافظتين مختلفتين'), findsWidgets);
  });

  testWidgets('save as draft stores everything and the draft restores it', (tester) async {
    final (_, _, drafts) = await _setup(tester, const ServiceOrderPage(kind: ServiceKind.furniture));
    await _pickAddr(tester, 'من (الاستلام)', 'البيت');
    await _pickAddr(tester, 'إلى (التسليم)', 'المخزن');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('زوّد كنبة ٣ مقاعد'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('زوّد كنبة ٣ مقاعد'));
    await tester.pump();
    await tester.tap(find.byTooltip('زوّد كنبة ٣ مقاعد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ كمسودة'));
    await tester.pumpAndSettle();
    final saved = await drafts.all();
    expect(saved.length, 1);
    expect(saved.first.data['qty']['sofa'], 2);
    expect(saved.first.data['pickupId'], 'a1');
    // فتح المسودة يرجّع نفس الخطوة والكميات
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.light,
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: ServiceOrderPage(kind: ServiceKind.furniture, draft: saved.first),
    ));
    await tester.pumpAndSettle();
    expect(find.text('خطوة 2 من 3: الحمولة'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('address form: governorate loads its areas, saves structured address with pin fallback and extra phone', (tester) async {
    final (repo, _, _) = await _setup(tester, const AddressFormPage(showTiles: false));
    await tester.enterText(find.byType(TextFormField).at(0), 'الشغل');
    await tester.tap(find.text('المحافظة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإسكندرية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المنطقة'));
    await tester.pumpAndSettle();
    expect(find.text('سموحة'), findsOneWidget);
    expect(find.text('وسط البلد'), findsNothing); // من القاهرة مش الإسكندرية
    await tester.tap(find.text('سموحة').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'شارع فوزي معاذ عمارة 5');
    await tester.enterText(find.byType(TextFormField).at(2), '01011112222');
    await tester.tap(find.text('حفظ العنوان'));
    await tester.pumpAndSettle();
    expect(repo.saved.single['address'], 'الإسكندرية - سموحة - شارع فوزي معاذ عمارة 5');
    expect(repo.saved.single['phone'], '01011112222');
    expect(repo.saved.single['lat'], closeTo(31.2156, 0.001));
  });
}
