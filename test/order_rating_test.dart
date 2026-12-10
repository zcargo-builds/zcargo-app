import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/di/locator.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/trip_event.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/order_rating.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';
import 'package:zcargo_app/features/orders/view/order_rating_card.dart';
import 'package:zcargo_app/features/orders/model/shipment_box.dart';

/// بديل بسيط: كل الدوال غير المستخدمة ترمي استثناءً.
class _FakeOrders implements OrdersRepository {
  @override
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async => throw UnimplementedError('tripEvents');

  _FakeOrders({this.existing, this.rateResult});

  final OrderRating? existing;
  final Result<OrderRating>? rateResult;
  int rateCalls = 0;
  int lastStars = 0;
  String? lastComment;

  @override
  Future<Result<OrderRating?>> rating(String orderId) async {
    return Success(existing);
  }

  @override
  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) async {
    rateCalls++;
    lastStars = stars;
    lastComment = comment;
    return rateResult ?? Success(OrderRating(stars: stars, comment: comment));
  }

  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) => throw UnimplementedError();

  @override
  Future<Result<Order>> byId(String id) => throw UnimplementedError();

  @override
  Future<Result<OrderQuoteResult>> create({
    List<ShipmentBox>? boxes,
    required String pickupAddress,
    required String dropoffAddress,
    double? weightKg,
    double? volumeM3,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    String? cargoDescription,
    bool requiresCooling = false,
    String? truckTypeId,
    String? clientReference,
    String? recipientName,
    String? recipientPhone,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    String scope = 'domestic',
    String? intlLaneId,
    String? originCountry,
    String? destinationCountry,
    String? incoterm,
    String? mode,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<Quote>> quote(String orderId, {String? mode}) => throw UnimplementedError();
}

Future<void> _pumpCard(WidgetTester tester, _FakeOrders repo, {String status = 'delivered'}) async {
  await locator.reset();
  locator.registerSingleton<OrdersRepository>(repo);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: OrderRatingCard(orderId: 'o-1', status: status),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() async => locator.reset());

  testWidgets('لا يظهر شيء قبل التسليم', (tester) async {
    final repo = _FakeOrders();
    await _pumpCard(tester, repo, status: 'in_transit');
    expect(find.text('أضف تقييمك'), findsNothing);
    expect(find.text('قيّم الشحنة'), findsNothing);
  });

  testWidgets('بعد التسليم يعرض زر التقييم، وبعد الإرسال يعرض النجوم', (tester) async {
    final repo = _FakeOrders();
    await _pumpCard(tester, repo);
    expect(find.text('أضف تقييمك'), findsOneWidget);

    await tester.tap(find.text('أضف تقييمك'));
    await tester.pumpAndSettle();
    expect(find.text('قيّم الشحنة'), findsNWidgets(2));

    // النجمة الخامسة
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(4));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'خدمة ممتازة');
    await tester.tap(find.text('إرسال التقييم'));
    await tester.pumpAndSettle();

    expect(repo.rateCalls, 1);
    expect(repo.lastStars, 5);
    expect(repo.lastComment, 'خدمة ممتازة');
    expect(find.text('تقييمك'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    expect(find.text('خدمة ممتازة'), findsOneWidget);
    expect(find.text('أضف تقييمك'), findsNothing);
  });

  testWidgets('لا يرسل بدون اختيار نجوم', (tester) async {
    final repo = _FakeOrders();
    await _pumpCard(tester, repo);
    await tester.tap(find.text('أضف تقييمك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال التقييم'));
    await tester.pumpAndSettle();

    expect(repo.rateCalls, 0);
    expect(find.text('اختر عدد النجوم أولاً'), findsOneWidget);
  });

  testWidgets('يعرض رسالة واضحة لو الطلب اتقيّم قبل كده', (tester) async {
    final repo = _FakeOrders(
      rateResult: const Err<OrderRating>(
        ApiException(code: 'order_already_rated', message: 'order_already_rated', statusCode: 409),
      ),
    );
    await _pumpCard(tester, repo);
    await tester.tap(find.text('أضف تقييمك'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال التقييم'));
    await tester.pumpAndSettle();

    expect(repo.rateCalls, 1);
    expect(find.text('الطلب اتقيّم قبل كده'), findsOneWidget);
  });

  testWidgets('يعرض التقييم الموجود من السيرفر بدون زر إضافة', (tester) async {
    final repo = _FakeOrders(existing: const OrderRating(stars: 4, comment: 'كويس'));
    await _pumpCard(tester, repo);
    expect(find.text('4/5'), findsOneWidget);
    expect(find.text('كويس'), findsOneWidget);
    expect(find.text('أضف تقييمك'), findsNothing);
  });
}
