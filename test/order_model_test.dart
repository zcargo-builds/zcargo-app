import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/orders/model/order.dart';

void main() {
  group('Order.fromJson', () {
    test('parses snake_case payload from the live API', () {
      final order = Order.fromJson({
        'id': 'o-1',
        'status': 'confirmed',
        'client_reference': 'NILE-1044',
        'pickup_address': 'ميناء الإسكندرية',
        'dropoff_address': 'مدينة نصر، القاهرة',
        'weight_kg': 6000,
        'created_at': '2026-12-03T06:00:00Z',
        'trip_id': 't-9',
        'price_total': '1250.50',
      });

      expect(order.id, 'o-1');
      expect(order.status, 'confirmed');
      expect(order.clientReference, 'NILE-1044');
      expect(order.pickupAddress, 'ميناء الإسكندرية');
      expect(order.weightKg, 6000);
      expect(order.tripId, 't-9');
      expect(order.priceTotal, 1250.50);
      expect(order.createdAt, isNotNull);
    });

    test('falls back to nested pickup/dropoff objects and camelCase', () {
      final order = Order.fromJson({
        'orderId': 'o-2',
        'status': 'quoted',
        'pickup': {'address': 'برج العرب'},
        'dropoff': {'address': 'طنطا'},
      });

      expect(order.id, 'o-2');
      expect(order.pickupAddress, 'برج العرب');
      expect(order.dropoffAddress, 'طنطا');
      expect(order.weightKg, isNull);
    });

    test('never throws on an empty payload', () {
      final order = Order.fromJson(const <String, dynamic>{});
      expect(order.id, '');
      expect(order.status, 'unknown');
    });

    test('parses price_amount, the column the backend actually sends', () {
      final o = Order.fromJson({'id': 'o1', 'status': 'confirmed', 'price_amount': 12500});
      expect(o.priceTotal, 12500);
    });
  });
}
