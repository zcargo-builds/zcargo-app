import '../../../core/api/json_util.dart';

/// صف طلب في مكتب العمليات: من `GET /v1/admin/orders` (عبر كل الشركات)
/// أو من `GET /v1/orders` لشركة واحدة. القراءة متسامحة مع أسماء الحقول.
class AdminOrder {
  const AdminOrder({
    required this.id,
    required this.status,
    this.reference,
    this.pickupAddress,
    this.dropoffAddress,
    this.weightKg,
    this.distanceKm,
    this.amount,
    this.currency = 'EGP',
    this.truckClass,
    this.plate,
    this.driverName,
    this.companyName,
    this.createdAt,
    this.tripId,
    this.shipmentScope,
    this.pickupWindowStart,
  });

  final String id;

  /// الموعد المطلوب للتحميل. فاضي = أقرب وقت متاح.
  final DateTime? pickupWindowStart;
  final String status;
  final String? reference;
  final String? pickupAddress;
  final String? dropoffAddress;
  final double? weightKg;
  final double? distanceKm;
  final double? amount;
  final String currency;
  final String? truckClass;
  final String? plate;
  final String? driverName;
  final String? companyName;
  final DateTime? createdAt;
  final String? tripId;

  /// 'domestic' أو 'international'. الشحن الدولي بيتسعّر بالوزن، والمسافة
  /// بتتخزن صفر، فإظهارها "0 كم" في القائمة كان بيتقري كرقم غلط.
  final String? shipmentScope;

  bool get showsRoadDistance => (shipmentScope ?? 'domestic') == 'domestic';

  /// الملغي مش محتاج تعيين: مفيش رحلة هتتنفذ عليه.
  bool get needsAssignment => status != 'cancelled' && (tripId == null || tripId!.isEmpty);

  bool get isLive =>
      status == 'scheduled' ||
      status == 'assigned' ||
      status == 'driver_en_route' ||
      status == 'at_pickup' ||
      status == 'loaded' ||
      status == 'in_transit' ||
      status == 'at_dropoff';

  factory AdminOrder.fromJson(Map<String, dynamic> json) {
    final truck = asMap(json['truck']);
    final driver = asMap(json['driver']);
    final company = asMap(json['company']);
    return AdminOrder(
      id: asString(json, ['id', 'order_id']) ?? '',
      status: asString(json, ['status', 'order_status']) ?? 'unknown',
      reference: asString(json, ['client_reference', 'reference', 'code']),
      pickupAddress: asString(json, ['pickup_address', 'pickupAddress']),
      dropoffAddress: asString(json, ['dropoff_address', 'dropoffAddress']),
      weightKg: asDouble(json, ['weight_kg', 'weightKg']),
      distanceKm: asDouble(json, ['distance_km', 'distanceKm']),
      amount: asDouble(json, ['price_amount', 'price_total', 'total', 'amount']),
      currency: asString(json, ['currency']) ?? 'EGP',
      truckClass: asString(json, ['truck_type_name_ar', 'truck_type_code', 'truck_class']) ??
          asString(truck, ['truck_type_name_ar', 'truck_type_code']),
      plate: asString(json, ['plate_no', 'truck_plate', 'plate']) ?? asString(truck, ['plate_no']),
      driverName: asString(json, ['driver_name', 'driver_full_name']) ??
          asString(driver, ['full_name', 'name']),
      companyName: asString(json, ['company_name']) ?? asString(company, ['name']),
      createdAt: asDate(json, ['created_at', 'createdAt']),
      pickupWindowStart: asDate(json, ['pickup_window_start', 'pickupWindowStart']),
      tripId: asString(json, ['trip_id', 'current_trip_id']),
      shipmentScope: asString(json, ['shipment_scope', 'shipmentScope']),
    );
  }
}
