import '../../../core/api/json_util.dart';

/// ملخص لوحة الأدمن كما يرجعه `GET /v1/finance/overview`
/// (وهو `analytics.summary()` مضافًا إليه تعرّض COD).
class AdminSummary {
  const AdminSummary({
    this.orders = 0,
    this.trips = 0,
    this.completedTrips = 0,
    this.revenue = 0,
    this.commission = 0,
    this.pendingPayouts = 0,
    this.pendingPayoutAmount = 0,
    this.ledgerBalance = 0,
    this.cod = const CodExposure(),
    this.flags = const <FeatureFlag>[],
  });

  final int orders;
  final int trips;
  final int completedTrips;
  final double revenue;
  final double commission;
  final int pendingPayouts;
  final double pendingPayoutAmount;
  final double ledgerBalance;
  final CodExposure cod;
  final List<FeatureFlag> flags;

  /// نسبة الرحلات المكتملة من كل الرحلات.
  double get completionRate => trips == 0 ? 0 : completedTrips / trips;

  factory AdminSummary.fromJson(Map<String, dynamic> json) {
    final codJson = asMap(json['cod']) ?? asMap(json['exposure']);
    final rawFlags = json['featureFlags'] ?? json['feature_flags'];
    return AdminSummary(
      orders: _int(json, ['orders', 'orderCount', 'order_count']),
      trips: _int(json, ['trips', 'tripCount', 'trip_count']),
      completedTrips: _int(json, ['completedTrips', 'completed_trips', 'completed']),
      revenue: _num(json, ['revenue', 'grossRevenue', 'gross_revenue']),
      commission: _num(json, ['commission', 'commissionTotal', 'commission_total']),
      pendingPayouts: _int(json, ['pendingPayouts', 'pending_payouts']),
      pendingPayoutAmount: _num(json, ['pendingPayoutAmount', 'pending_payout_amount']),
      ledgerBalance: _num(json, ['ledgerBalance', 'ledger_balance']),
      cod: CodExposure.fromJson(codJson ?? const <String, dynamic>{}),
      flags: rawFlags is List
          ? rawFlags
              .whereType<Map>()
              .map((e) => FeatureFlag.fromJson(Map<String, dynamic>.from(e)))
              .toList(growable: false)
          : const <FeatureFlag>[],
    );
  }

  static int _int(Map<String, dynamic> json, List<String> keys) {
    final value = asDouble(json, keys);
    return value?.round() ?? 0;
  }

  static double _num(Map<String, dynamic> json, List<String> keys) =>
      asDouble(json, keys) ?? 0;
}

/// تعرّض النقدية: ما تدين به المنصة للشاحنين، وما يدان به السائقون، وما ينتظر التسوية.
class CodExposure {
  const CodExposure({
    this.owedToShippers = 0,
    this.driverShortages = 0,
    this.awaitingSettlement = 0,
  });

  final double owedToShippers;
  final double driverShortages;
  final double awaitingSettlement;

  double get total => owedToShippers + driverShortages + awaitingSettlement;

  factory CodExposure.fromJson(Map<String, dynamic> json) => CodExposure(
        owedToShippers: asDouble(json, ['owedToShippers', 'owed_to_shippers', 'cod_payable']) ?? 0,
        driverShortages: asDouble(json, ['driverShortages', 'driver_shortages', 'driver_receivable']) ?? 0,
        awaitingSettlement:
            asDouble(json, ['awaitingSettlement', 'awaiting_settlement', 'pending']) ?? 0,
      );
}

class FeatureFlag {
  const FeatureFlag({required this.key, required this.enabled});

  final String key;
  final bool enabled;

  factory FeatureFlag.fromJson(Map<String, dynamic> json) => FeatureFlag(
        key: asString(json, ['key', 'name']) ?? '—',
        enabled: json['enabled'] == true,
      );
}

/// نقطة يومية من `GET /v1/analytics/daily`، وهي صفوف `fn_analytics_daily`:
/// (day, orders, trips_completed, revenue, commission, on_time, late, match_rate).
class DailyPoint {
  const DailyPoint({
    required this.day,
    this.orders = 0,
    this.tripsCompleted = 0,
    this.revenue = 0,
    this.commission = 0,
    this.onTime = 0,
    this.late = 0,
  });

  final DateTime day;
  final int orders;
  final int tripsCompleted;
  final double revenue;
  final double commission;
  final int onTime;
  final int late;

  /// نسبة التسليم في الموعد لهذا اليوم.
  double get onTimeRate {
    final total = onTime + late;
    return total == 0 ? 0 : onTime / total;
  }

  /// يحوّل صفًا من دالة التحليلات اليومية. أي صف بلا تاريخ يُهمل.
  static DailyPoint? fromJson(Map<String, dynamic> json) {
    final day = asDate(json, ['day', 'date', 'day_start', 'bucket']);
    if (day == null) return null;
    return DailyPoint(
      day: day,
      orders: (asDouble(json, ['orders', 'order_count']) ?? 0).round(),
      tripsCompleted: (asDouble(json, ['trips_completed', 'delivered', 'completed']) ?? 0).round(),
      revenue: asDouble(json, ['revenue', 'gross']) ?? 0,
      commission: asDouble(json, ['commission']) ?? 0,
      onTime: (asDouble(json, ['on_time']) ?? 0).round(),
      late: (asDouble(json, ['late']) ?? 0).round(),
    );
  }
}
