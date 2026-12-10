import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/di/locator.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/order_rating.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';
import 'package:zcargo_app/features/orders/model/trip_event.dart';
import 'package:zcargo_app/features/orders/view/order_timeline_card.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:zcargo_app/features/orders/model/shipment_box.dart';

class _FakeOrders implements OrdersRepository {
  _FakeOrders(this.events);
  final List<TripEvent> events;

  @override
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async => Success(events);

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
  @override
  Future<Result<OrderRating?>> rating(String orderId) => throw UnimplementedError();
  @override
  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) =>
      throw UnimplementedError();
}

void main() {
  test('TripEvent parses the API row', () {
    final e = TripEvent.fromJson({
      'id': 'e1',
      'from_status': 'assigned',
      'to_status': 'loaded',
      'note': 'تم التحميل',
      'created_at': '2026-12-04T10:00:00Z',
      'actor_name': 'سواق',
    });
    expect(e.toStatus, 'loaded');
    expect(e.createdAt, isNotNull);
    expect(isFinalTripStatus('delivered'), isTrue);
    expect(isFinalTripStatus('in_transit'), isFalse);
  });

  testWidgets('timeline shows each status in order', (tester) async {
    await locator.reset();
    locator.registerSingleton<OrdersRepository>(_FakeOrders([
      TripEvent.fromJson({'id': '1', 'to_status': 'assigned', 'created_at': '2026-12-04T10:00:00Z'}),
      TripEvent.fromJson({'id': '2', 'to_status': 'delivered', 'created_at': '2026-12-04T12:30:00Z'}),
    ]));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SingleChildScrollView(child: OrderTimelineCard(tripId: 't1'))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('تتبّع الحالة'), findsOneWidget);
    final ctx = tester.element(find.byType(OrderTimelineCard));
    final l10n = AppLocalizations.of(ctx);
    expect(find.text(l10n.statusAssigned), findsOneWidget);
    expect(find.text(l10n.statusDelivered), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
