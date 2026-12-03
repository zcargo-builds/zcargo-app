import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/model/admin_account.dart';
import 'package:zcargo_app/features/admin/model/admin_order.dart';
import 'package:zcargo_app/features/admin/model/admin_summary.dart';
import 'package:zcargo_app/features/admin/model/cod_collection.dart';
import 'package:zcargo_app/features/admin/model/fleet.dart';

void main() {
  group('AdminSummary', () {
    test('reads the finance/overview payload including COD exposure', () {
      final summary = AdminSummary.fromJson({
        'orders': 128,
        'trips': 96,
        'completedTrips': 74,
        'revenue': '486300.00',
        'commission': 58356,
        'pendingPayouts': 4,
        'pendingPayoutAmount': 48200,
        'ledgerBalance': 0,
        'cod': {
          'owedToShippers': 96400,
          'driverShortages': 1850,
          'awaitingSettlement': 41200,
        },
        'featureFlags': [
          {'key': 'cod_enabled', 'enabled': true},
        ],
      });

      expect(summary.orders, 128);
      expect(summary.completedTrips, 74);
      expect(summary.revenue, 486300);
      expect(summary.cod.driverShortages, 1850);
      expect(summary.flags.single.key, 'cod_enabled');
      expect(summary.completionRate, closeTo(74 / 96, 0.0001));
    });

    test('falls back to zeros when the payload is empty', () {
      final summary = AdminSummary.fromJson(const <String, dynamic>{});
      expect(summary.orders, 0);
      expect(summary.revenue, 0);
      expect(summary.cod.owedToShippers, 0);
      expect(summary.completionRate, 0);
    });
  });

  group('DailyPoint', () {
    test('reads fn_analytics_daily columns', () {
      final point = DailyPoint.fromJson({
        'day': '2026-12-02T00:00:00.000Z',
        'orders': 26,
        'trips_completed': 18,
        'revenue': '84200.00',
        'commission': '10104.00',
        'on_time': 16,
        'late': 2,
      });

      expect(point, isNotNull);
      expect(point!.orders, 26);
      expect(point.tripsCompleted, 18);
      expect(point.revenue, 84200);
      expect(point.onTimeRate, closeTo(16 / 18, 0.0001));
    });

    test('a row without a date is dropped instead of shown as today', () {
      expect(DailyPoint.fromJson({'orders': 5}), isNull);
    });
  });

  group('AdminOrder', () {
    test('reads a cross-tenant order row with its truck facts', () {
      final order = AdminOrder.fromJson({
        'id': 'ord-1',
        'status': 'in_transit',
        'client_reference': 'NILE-4471',
        'pickup_address': 'ميناء الإسكندرية',
        'dropoff_address': 'مدينة نصر',
        'weight_kg': '6400.00',
        'distance_km': 225,
        'price_amount': '3775.00',
        'trip_id': 'trip-1',
        'plate_no': 'أ ب ج 1284',
        'driver_name': 'محمود فتحي',
        'created_at': '2026-12-03T05:40:00.000Z',
      });

      expect(order.reference, 'NILE-4471');
      expect(order.weightKg, 6400);
      expect(order.distanceKm, 225);
      expect(order.plate, 'أ ب ج 1284');
      expect(order.needsAssignment, isFalse);
      expect(order.isLive, isTrue);
    });

    test('an order with no trip needs assignment', () {
      final order = AdminOrder.fromJson({'id': 'ord-2', 'status': 'scheduled'});
      expect(order.needsAssignment, isTrue);
      expect(order.isLive, isTrue);
    });
  });

  group('Fleet models', () {
    test('truck type merges pricing rules by code', () {
      final type = TruckType.fromJson({
        'code': 'jumbo',
        'name_ar': 'جامبو',
        'max_weight_kg': '4000.00',
        'max_volume_m3': '20.00',
      }).withPricing({
        'truck_type_code': 'jumbo',
        'base_fare': 250,
        'per_km': 9.5,
        'per_ton_over_first': 40,
      });

      expect(type.hasPricing, isTrue);
      expect(type.baseFare, 250);
      expect(type.perKm, 9.5);
      expect(type.perTonOverFirst, 40);
      expect(type.maxWeightKg, 4000);
    });

    test('fleet truck reads analytics columns', () {
      final truck = FleetTruck.fromJson({
        'truck_id': 't1',
        'plate_no': 'أ ب ج 1284',
        'trips': 42,
        'completed': 38,
        'utilisation_pct': '78.40',
        'revenue': '96400.00',
      });

      expect(truck.plate, 'أ ب ج 1284');
      expect(truck.utilisationPct, 78.4);
      expect(truck.revenue, 96400);
    });
  });

  group('CodCollection', () {
    test('shortfall is the gap between expected and collected', () {
      final collection = CodCollection.fromJson({
        'id': 'cod-1',
        'status': 'short',
        'expected_amount': '4200.00',
        'collected_amount': '3850.00',
        'net_payable': '3740.00',
      });

      expect(collection.shortfall, closeTo(350, 0.001));
      expect(collection.hasShortfall, isTrue);
      expect(collection.isSettleable, isTrue);
    });

    test('a pending collection is not settleable and has no shortfall yet', () {
      final collection = CodCollection.fromJson({
        'id': 'cod-2',
        'status': 'pending',
        'expected_amount': 1420,
      });

      expect(collection.shortfall, 0);
      expect(collection.isSettleable, isFalse);
    });
  });

  group('AdminAccount', () {
    test('credit usage and over-limit flag come from receivables', () {
      final account = AdminAccount.fromJson({
        'account_id': 'a2',
        'name': 'الدلتا للخدمات اللوجستية',
        'code': 'DELTA',
        'credit_limit': '30000.00',
        'outstanding': '33800.00',
        'over_limit': true,
      });

      expect(account.overLimit, isTrue);
      expect(account.creditUsage, 1);
      expect(account.receivable, 33800);
    });
  });
}
