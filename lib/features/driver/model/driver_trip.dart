import '../../../core/api/json_util.dart';

/// رحلة السائق — GET /v1/driver/trips
///
/// الحقول الأساسية (id, status, started_at...) يرجعها الـAPI اليوم من جدول trips.
/// بقية الحقول (المسار، اللوحة، الوزن، الأجرة، التحصيل) اختيارية: تُعرض عند وجودها
/// وتبقى فارغة حتى يضيفها الباكند إلى ردّ الرحلات.
class DriverTrip {
  const DriverTrip({
    required this.id,
    required this.status,
    this.orderReference,
    this.pickupAddress,
    this.dropoffAddress,
    this.truckPlate,
    this.startedAt,
    this.orderId,
    this.truckClass,
    this.weightKg,
    this.distanceKm,
    this.fareAmount,
    this.codAmount,
    this.cargo,
    this.codStatus,
    this.pickupWindowStart,
  });

  final String id;
  final String status;
  final String? orderReference;
  final String? pickupAddress;
  final String? dropoffAddress;
  final String? truckPlate;
  final DateTime? startedAt;
  final String? orderId;
  final String? truckClass;
  final double? weightKg;
  final double? distanceKm;
  final double? fareAmount;
  final double? codAmount;
  final String? cargo;

  /// الموعد اللي العميل اختاره للتحميل (Cairo). فاضي = أقرب وقت متاح.
  final DateTime? pickupWindowStart;

  /// حالة التحصيل في الباكند: expected, collected, short, refused, settled...
  final String? codStatus;

  static const Set<String> _finished = {'delivered', 'completed', 'closed', 'cancelled', 'failed'};

  bool get isActive => !_finished.contains(status);
  bool get isException => status == 'failed' || status == 'cancelled';
  bool get isDone => status == 'delivered' || status == 'completed' || status == 'closed';
  bool get hasCod => (codAmount ?? 0) > 0;

  /// عليه نقدية لم تُحصَّل بعد (لا حالة معروفة تعني غير مسجّلة كمحصّلة).
  bool get codOutstanding => hasCod && (codStatus == null || codStatus == 'expected');

  factory DriverTrip.fromJson(Map<String, dynamic> json) {
    final pickup = asMap(json['pickup']);
    final dropoff = asMap(json['dropoff']);
    final truck = asMap(json['truck']);
    final order = asMap(json['order']);
    return DriverTrip(
      id: asString(json, ['id', 'tripId', 'trip_id']) ?? '',
      status: asString(json, ['status']) ?? 'unknown',
      orderId: asString(json, ['orderId', 'order_id']),
      orderReference: asString(json, ['orderReference', 'order_reference', 'clientReference', 'client_reference']) ??
          asString(order, ['clientReference', 'client_reference']),
      pickupAddress:
          asString(json, ['pickupAddress', 'pickup_address']) ?? asString(pickup, ['address']),
      dropoffAddress:
          asString(json, ['dropoffAddress', 'dropoff_address']) ?? asString(dropoff, ['address']),
      truckPlate: asString(json, ['truckPlate', 'truck_plate', 'plate']) ?? asString(truck, ['plate']),
      truckClass: asString(json, ['truckClass', 'truck_type_name_ar', 'truckTypeNameAr']) ??
          asString(truck, ['typeNameAr', 'truck_type_name_ar']),
      startedAt: asDate(json, ['startedAt', 'started_at', 'assignedAt', 'assigned_at']),
      weightKg: asDouble(json, ['weightKg', 'weight_kg']) ?? asDouble(order, ['weightKg', 'weight_kg']),
      distanceKm: asDouble(json, ['distanceKm', 'distance_km']) ?? asDouble(order, ['distanceKm', 'distance_km']),
      fareAmount: asDouble(json, ['fareAmount', 'fare_amount', 'priceTotal', 'price_total']) ??
          asDouble(order, ['priceTotal', 'price_total']),
      codAmount: asDouble(json, ['codAmount', 'cod_amount']),
      codStatus: asString(json, ['codStatus', 'cod_status']),
      pickupWindowStart: asDate(json, ['pickupWindowStart', 'pickup_window_start']),
      cargo: asString(json, ['cargo', 'cargoDescription', 'cargo_description']) ??
          asString(order, ['cargoDescription', 'cargo_description']),
    );
  }
}

/// إجراء متاح على الرحلة — GET /v1/trips/:id/actions.
/// الباكند يرجع قائمة حالات هدف (مثل "at_pickup")، و[action] هي الحالة الهدف
/// نفسها لأن /transition يستقبلها في الحقل `to`.
class TripAction {
  const TripAction({required this.action, this.label, this.toStatus});

  final String action;
  final String? label;
  final String? toStatus;

  String get target => toStatus ?? action;

  factory TripAction.fromJson(Map<String, dynamic> json) {
    final raw = asString(json, ['action', 'name', 'code', 'to', 'status']) ?? '';
    return TripAction(
      action: raw,
      label: asString(json, ['label', 'title']) ?? raw,
      toStatus: asString(json, ['to', 'toStatus', 'to_status', 'status']),
    );
  }

  factory TripAction.fromStatus(String status) => TripAction(action: status, toStatus: status);
}
