import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';

const _stubOrder = Order(id: 'o-1', status: 'confirmed');

void main() {
  test('parses a domestic quote from the API shape', () {
    final q = Quote.fromJson(const {
      'baseFare': 250,
      'distanceFare': 130,
      'weightFare': 0,
      'coolingFee': 0,
      'waitingFee': 0,
      'taxPercent': 0,
      'taxAmount': 0,
      'total': 380,
      'currency': 'EGP',
      'distanceKm': 10.8,
      'distanceSource': 'computed',
      'quoteId': 'q-1',
    });

    expect(q.isInternational, isFalse);
    expect(q.total, 380);
    expect(q.distanceKm, closeTo(10.8, 0.001));
    expect(q.distanceSource, 'computed');
  });

  test('parses an international quote with chargeable weight', () {
    final q = Quote.fromJson(const {
      'scope': 'international',
      'mode': 'air',
      'chargeableWeightKg': 167,
      'freight': 53440,
      'customsFee': 1200,
      'docsFee': 350,
      'total': 54990,
      'currency': 'EGP',
      'quoteId': 'q-2',
    });

    expect(q.isInternational, isTrue);
    expect(q.mode, 'air');
    expect(q.chargeableWeightKg, 167);
    expect(q.total, 54990);
  });

  test('keeps an order when the quote failed', () {
    const result = OrderQuoteResult(order: _stubOrder, quote: null, quoteError: 'distance_unavailable');
    expect(result.quote, isNull);
    expect(result.quoteError, 'distance_unavailable');
  });
}
