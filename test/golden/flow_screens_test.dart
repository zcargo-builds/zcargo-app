import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/data/draft_store.dart';
import 'package:zcargo_app/features/client/flow/service_flow.dart';
import 'package:zcargo_app/features/client/view/address_form_page.dart';
import 'package:zcargo_app/features/client/view/location_picker_page.dart';
import 'package:zcargo_app/features/client/view/quote_breakdown_page.dart';
import 'package:zcargo_app/features/client/view/service_order_page.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';
import '../support/client_fakes.dart';

Future<void> _fonts() async {
  final cairo = await rootBundle.load('assets/fonts/Cairo-Variable.ttf');
  await (FontLoader('Cairo')..addFont(Future<ByteData>.value(cairo))).load();
  final home = Platform.environment['HOME'] ?? '';
  final icons = File('$home/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync()))))).load();
  }
}

Widget _app(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      theme: AppTheme.light,
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: home,
    );

void main() {
  setUpAll(() async {
    await _fonts();
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    final g = GetIt.instance;
    await g.reset();
    g
      ..registerSingleton<ClientRepository>(FakeClientRepo())
      ..registerSingleton<OrdersRepository>(FakeOrdersRepo())
      ..registerSingleton<DraftStore>(MemoryDraftStore());
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(page));
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String n) => expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/v16_$n.png'));

  testWidgets('furniture step 1 and 2 and review', (tester) async {
    await open(tester, const ServiceOrderPage(kind: ServiceKind.furniture));
    await tester.tap(find.text('من (الاستلام)'));
    await tester.pumpAndSettle();
    await shot(tester, '1_address_sheet');
    await tester.tap(find.text('البيت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلى (التسليم)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المخزن').last);
    await tester.pumpAndSettle();
    await shot(tester, '2_route');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ربع نقل'));
    await tester.pumpAndSettle();
    await shot(tester, '3_furniture');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await shot(tester, '4_review');
  });

  testWidgets('freight step', (tester) async {
    await open(tester, const ServiceOrderPage(kind: ServiceKind.freight));
    await tester.tap(find.text('من (الاستلام)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('البيت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلى (التسليم)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المخزن').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '2.5');
    await tester.enterText(find.byType(TextField).at(1), '14');
    await tester.pumpAndSettle();
    await shot(tester, '5_freight');
  });

  testWidgets('parcel + governorates', (tester) async {
    await open(tester, const ServiceOrderPage(kind: ServiceKind.parcel));
    await tester.tap(find.text('من (الاستلام)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('البيت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلى (التسليم)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المخزن').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('زوّد متوسط'));
    await tester.tap(find.byTooltip('زوّد متوسط'));
    await tester.pumpAndSettle();
    await shot(tester, '6_parcel');
  });

  testWidgets('address form with governorate and areas', (tester) async {
    await open(tester, const AddressFormPage(showTiles: false));
    await tester.tap(find.text('المحافظة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإسكندرية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المنطقة'));
    await tester.pumpAndSettle();
    await shot(tester, '7_address_areas');
  });

  testWidgets('map picker', (tester) async {
    await open(tester, const LocationPickerPage(showTiles: false));
    await shot(tester, '8_picker');
  });

  testWidgets('quote breakdown', (tester) async {
    await open(
      tester,
      QuoteBreakdownPage(
        truckName: 'ربع نقل',
        loadSummary: '1 سرير مزدوج، 1 ثلاجة',
        result: OrderQuoteResult(
          order: const Order(id: 'abcdef1234567890', status: 'confirmed', pickupAddress: 'الإسكندرية - سموحة - شارع 14', dropoffAddress: 'القاهرة - مدينة نصر - شارع 9'),
          quote: const Quote(scope: 'domestic', total: 2995.46, currency: 'EGP', distanceKm: 183.03, distanceSource: 'computed', baseFare: 250, distanceFare: 2745.46, perKm: 15, weightFare: 0, taxPercent: 0, taxAmount: 0),
        ),
      ),
    );
    await shot(tester, '9_breakdown');
  });

  testWidgets('quote breakdown with weights', (tester) async {
    await open(
      tester,
      QuoteBreakdownPage(
        truckName: 'تريلا',
        loadSummary: '20 كرتونة',
        result: OrderQuoteResult(
          order: const Order(
            id: 'abcdef1234567890',
            status: 'confirmed',
            pickupAddress: 'الإسكندرية - سموحة - شارع 14',
            dropoffAddress: 'القليوبية - شبرا الخيمة - شارع 9',
          ),
          quote: const Quote(
            scope: 'domestic',
            total: 4048.32,
            currency: 'EGP',
            distanceKm: 172.42,
            distanceSource: 'computed',
            baseFare: 250,
            distanceFare: 3448.4,
            perKm: 20,
            weightFare: 349.92,
            taxPercent: 0,
            taxAmount: 0,
            actualWeightKg: 80,
            volumetricWeightKg: 2916,
            chargeableWeightKg: 2916,
            chargeableBasis: 'volumetric',
            volumetricDivisor: 5000,
          ),
        ),
      ),
    );
    // بننزل شوية عشان الأوزان وسطور السعر والإجمالي يبانوا في صورة واحدة.
    await tester.drag(find.byType(ListView).first, const Offset(0, -230));
    await tester.pumpAndSettle();
    await shot(tester, '10_breakdown_weights');
  });

  testWidgets('quote breakdown: weight charged from the first kilo', (tester) async {
    await open(
      tester,
      QuoteBreakdownPage(
        truckName: 'نقل 5 طن',
        loadSummary: '4.5 طن',
        result: OrderQuoteResult(
          order: const Order(
            id: 'abcdef1234567890',
            status: 'confirmed',
            pickupAddress: 'الإسكندرية - سموحة - شارع 14',
            dropoffAddress: 'القاهرة - مدينة نصر - شارع 9',
          ),
          quote: const Quote(
            scope: 'domestic',
            total: 3535.46,
            currency: 'EGP',
            distanceKm: 183.03,
            distanceSource: 'computed',
            baseFare: 250,
            distanceFare: 2745.46,
            perKm: 15,
            weightFare: 540,
            taxPercent: 0,
            taxAmount: 0,
            actualWeightKg: 4500,
            volumetricWeightKg: 0,
            chargeableWeightKg: 4500,
            chargeableBasis: 'actual',
            volumetricDivisor: 5000,
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -230));
    await tester.pumpAndSettle();
    await shot(tester, '11_weight_first_kilo');
  });
}
